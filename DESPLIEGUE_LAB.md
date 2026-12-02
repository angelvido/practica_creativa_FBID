# Despliegue rápido en el laboratorio

La evaluación intermedia solo requiere que funcione una predicción completa. No
es necesario utilizar Airflow ni dockerizar la aplicación.

## 1. Comprobar el ordenador

Desde la raíz del proyecto:

```bash
./lab/00_check_environment.sh
```

El ordenador debe disponer de Java 17, Python, Spark 4.1.1, Scala/SBT, Kafka y
MongoDB. El checker muestra un instalador independiente para cada herramienta
ausente. Por ejemplo:

```bash
./lab/install/00_install_java17.sh
./lab/install/10_install_sbt.sh
./lab/install/20_install_spark.sh
./lab/install/30_install_kafka.sh
```

No es necesario ejecutarlos todos: se ejecuta solamente el correspondiente a
la herramienta que aparezca como `FALTA`. Los instaladores no utilizan `sudo`;
guardan las distribuciones en `.tools/` y los scripts las detectan
automáticamente. Después de cada instalación se vuelve a ejecutar:

```bash
./lab/00_check_environment.sh
```

El checker también rechaza versiones de Java incompatibles con Spark. Si el
sistema utiliza Java 23 o superior, `00_install_java17.sh` instala un JDK 17
local y todos los scripts configuran `JAVA_HOME` automáticamente.

Si Kafka ya está instalado en otra ubicación, también se puede indicar su ruta:

```bash
export KAFKA_HOME=/ruta/a/kafka
```

## 2. Preparación paso a paso

Cada paso se ejecuta por separado. Al terminar uno, se puede comprobar su
resultado antes de continuar.

### Paso 10 — Descargar los datos

```bash
./lab/10_download_data.sh
```

### Paso 20 — Preparar Python

```bash
./lab/20_setup_python.sh
```

### Paso 30 — Arrancar MongoDB

Este proceso permanece abierto en su terminal:

```bash
./lab/30_start_mongo.sh
```

### Paso 40 — Importar las distancias

Ejecutar en otra terminal mientras MongoDB sigue activo:

```bash
./lab/40_import_distances.sh
```

### Paso 50 — Entrenar el modelo

```bash
./lab/50_train_model.sh
```

El entrenamiento genera el Random Forest y los transformadores dentro de
`models/`. Solo es necesario repetirlo si se eliminan los modelos o se quiere
reentrenar con nuevos datos.

### Paso 60 — Compilar el predictor

```bash
./lab/60_build_predictor.sh
```

Este paso genera el JAR Scala dentro de `flight_prediction/target/scala-2.13/`.

Después de la preparación hay que conservar, al menos:

- `models/`
- `data/origin_dest_distances.jsonl`
- `flight_prediction/target/scala-2.13/flight_prediction_2.13-*.jar`

Conviene copiar el proyecto preparado a una memoria USB o almacenamiento
personal. No se debe depender de entrenar el modelo durante la evaluación.

## 3. Arranque para la evaluación

Los pasos 10, 20, 40, 50 y 60 ya no se repiten. Abrir cuatro terminales desde
la raíz del proyecto y ejecutar, por orden:

Terminal 1 — MongoDB:

```bash
./lab/30_start_mongo.sh
```

Terminal 2 — Kafka:

```bash
./lab/70_start_kafka.sh
```

Terminal 3 — predictor Spark:

```bash
./lab/80_start_predictor.sh
```

Terminal 4 — servidor web Flask:

```bash
./lab/90_start_web.sh
```

Abrir en el navegador:

```text
http://localhost:5001/flights/delays/predict_kafka
```

Valores de prueba:

- `DepDelay`: `5`
- `Carrier`: `AA`
- `FlightDate`: `2016-12-25`
- `Origin`: `ATL`
- `Dest`: `SFO`

El navegador enviará la petición a Flask, Flask la publicará en Kafka, Spark
calculará la predicción y la guardará en MongoDB. La página hará polling hasta
mostrar el resultado.

## 4. Comprobar el progreso

Para seguir una predicción por Kafka, Spark y MongoDB, consultar
[`COMPROBACION_LAB.md`](COMPROBACION_LAB.md).

Después de cualquier paso se puede ejecutar:

```bash
./lab/00_check_environment.sh
```

El checker diferencia las herramientas instaladas de los artefactos generados
y muestra el siguiente script necesario para cada elemento ausente.

## 5. Si se cambia de ordenador

La ruta del proyecto se obtiene automáticamente mediante `PROJECT_HOME`; no es
necesario editar `MakePrediction.scala`. Los scripts funcionan aunque el
proyecto se copie a otro directorio.

Si se copia solamente `models/` pero se crea una base de MongoDB nueva, hay que
volver a importar las distancias, sin reentrenar el modelo:

```bash
./lab/40_import_distances.sh
```
