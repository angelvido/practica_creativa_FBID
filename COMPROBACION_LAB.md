# Comprobación de la predicción en el laboratorio

Esta guía permite seguir una petición desde la web hasta Kafka, Spark y
MongoDB. Todos los comandos se ejecutan desde la raíz de `practica_creativa`.

## URL de la predicción

Con Flask arrancado mediante `./lab/90_start_web.sh`, abrir:

```text
http://localhost:5001/flights/delays/predict_kafka
```

Valores de prueba:

- `DepDelay`: `5`
- `Carrier`: `AA`
- `FlightDate`: `2016-12-25`
- `Origin`: `ATL`
- `Dest`: `SFO`

Al pulsar `Submit`, la página debe mostrar primero `Processing...` y después
el resultado de la predicción.

## Arranque con logs guardados

Abrir cuatro terminales desde la raíz del proyecto. Los comandos muestran los
logs en pantalla y también los guardan en `.runtime/`.

Terminal 1 — MongoDB:

```bash
mkdir -p .runtime
./lab/30_start_mongo.sh 2>&1 | tee .runtime/mongo.log
```

Terminal 2 — Kafka 4.2 con KRaft:

```bash
mkdir -p .runtime
./lab/70_start_kafka.sh 2>&1 | tee .runtime/kafka.log
```

Terminal 3 — predictor Spark 4.1.1:

```bash
mkdir -p .runtime
./lab/80_start_predictor.sh 2>&1 | tee .runtime/spark-predictor.log
```

Terminal 4 — Flask:

```bash
mkdir -p .runtime
./lab/90_start_web.sh 2>&1 | tee .runtime/web.log
```

Para seguir posteriormente uno de los archivos:

```bash
tail -f .runtime/kafka.log
tail -f .runtime/spark-predictor.log
tail -f .runtime/web.log
```

## Comprobar Kafka

Preparar las rutas de los comandos Kafka instalados por el proyecto o
detectados en el sistema:

```bash
source ./lab/common.sh
KAFKA_HOME="$(find_kafka_home)"
```

Listar los topics:

```bash
"$KAFKA_HOME/bin/kafka-topics.sh" \
  --bootstrap-server localhost:9092 \
  --list
```

Describir el topic utilizado por la aplicación:

```bash
"$KAFKA_HOME/bin/kafka-topics.sh" \
  --bootstrap-server localhost:9092 \
  --describe \
  --topic flight-delay-ml-request
```

Ver las peticiones que ya se han publicado:

```bash
"$KAFKA_HOME/bin/kafka-console-consumer.sh" \
  --bootstrap-server localhost:9092 \
  --topic flight-delay-ml-request \
  --from-beginning
```

El consumidor permanece esperando mensajes. Después de abrirlo, se puede
enviar otra predicción desde la web y comprobar que aparece un JSON con campos
como `Origin`, `Dest`, `DepDelay`, `UUID` y `Distance`. Salir con `Ctrl+C`.

Consultar los offsets del topic:

```bash
"$KAFKA_HOME/bin/kafka-get-offsets.sh" \
  --bootstrap-server localhost:9092 \
  --topic flight-delay-ml-request
```

## Comprobar Spark

La terminal que ejecuta `./lab/80_start_predictor.sh` debe permanecer abierta.
Al enviar una petición, Spark debe procesar un nuevo microbatch y mostrar una
fila que incluya el mismo `UUID` publicado en Kafka y una columna `Prediction`.

Si el predictor se arrancó guardando el log, seguirlo desde otra terminal:

```bash
tail -f .runtime/spark-predictor.log
```

Buscar errores importantes en el log:

```bash
grep -nE 'ERROR|Exception|Caused by' .runtime/spark-predictor.log
```

## Comprobar MongoDB

Spark guarda los resultados en:

- Base de datos: `agile_data_science`
- Colección: `flight_delay_ml_response`

Mostrar las cinco predicciones más recientes con `mongosh`:

```bash
mongosh agile_data_science --quiet --eval \
  'db.flight_delay_ml_response.find().sort({_id: -1}).limit(5).forEach(printjson)'
```

Si el laboratorio dispone del cliente antiguo `mongo` en lugar de `mongosh`:

```bash
mongo agile_data_science --quiet --eval \
  'db.flight_delay_ml_response.find().sort({_id: -1}).limit(5).forEach(printjson)'
```

Contar las predicciones almacenadas:

```bash
mongosh agile_data_science --quiet --eval \
  'db.flight_delay_ml_response.countDocuments({})'
```

Vaciar solamente los resultados antes de repetir una prueba limpia:

```bash
mongosh agile_data_science --quiet --eval \
  'db.flight_delay_ml_response.deleteMany({})'
```

Este último comando no elimina las distancias entre aeropuertos ni los
modelos; solamente borra predicciones anteriores.

## Recorrido esperado

1. Flask recibe el formulario y publica un JSON en
   `flight-delay-ml-request`.
2. El consumidor de consola de Kafka muestra el JSON y su `UUID`.
3. Spark procesa el mensaje y genera la columna `Prediction`.
4. Spark inserta el resultado en `agile_data_science.flight_delay_ml_response`.
5. La web consulta MongoDB usando el `UUID` y muestra el resultado.

## Diagnóstico rápido

| Síntoma | Comprobación |
| --- | --- |
| La web no abre | Revisar `tail -f .runtime/web.log` y el puerto `5001`. |
| Se queda en `Processing...` | Comprobar primero Kafka, después Spark y finalmente MongoDB. |
| Kafka no recibe JSON | Revisar la terminal Flask y que Kafka escuche en `localhost:9092`. |
| Kafka recibe JSON pero MongoDB no cambia | Revisar excepciones en el log del predictor Spark. |
| MongoDB contiene la predicción pero la web espera | Comparar el `UUID` de Kafka con el documento de MongoDB. |
| Aparece `UnsupportedVersionException` | Actualizar la rama; Flask no debe fijar `api_version=(0,10)`. |
