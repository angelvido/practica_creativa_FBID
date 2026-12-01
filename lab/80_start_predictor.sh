#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_command spark-submit

jar_path="$(find "${PROJECT_HOME}/flight_prediction/target/scala-2.13" -maxdepth 1 -name 'flight_prediction_2.13-*.jar' -print -quit 2>/dev/null || true)"
[[ -n "${jar_path}" ]] || die "No existe el JAR. Ejecuta primero ./lab/60_build_predictor.sh."
[[ -d "${PROJECT_HOME}/models/spark_random_forest_classifier.flight_delays.5.0.bin" ]] || \
  die "No existe el modelo Random Forest. Ejecuta primero ./lab/50_train_model.sh."

cd "${PROJECT_HOME}" || die "No se puede entrar en ${PROJECT_HOME}."
printf '%s\n' "Modelo: ${PROJECT_HOME}/models"
exec spark-submit \
  --class es.upm.dit.ging.predictor.MakePrediction \
  --master 'local[*]' \
  --packages org.mongodb.spark:mongo-spark-connector_2.13:10.4.1,org.apache.spark:spark-sql-kafka-0-10_2.13:4.1.1 \
  "${jar_path}"
