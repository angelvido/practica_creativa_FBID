#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_command spark-submit
[[ -f "${PROJECT_HOME}/env/bin/activate" ]] || \
  die "Falta el entorno Python. Ejecuta primero ./lab/20_setup_python.sh."
[[ -f "${PROJECT_HOME}/data/simple_flight_delay_features.jsonl.bz2" ]] || \
  die "Falta el dataset. Ejecuta primero ./lab/10_download_data.sh."

source "${PROJECT_HOME}/env/bin/activate"
cd "${PROJECT_HOME}" || die "No se puede entrar en ${PROJECT_HOME}."

printf '%s\n' 'Entrenando el modelo Random Forest con Spark...'
python resources/train_spark_mllib_model.py .

[[ -d models/spark_random_forest_classifier.flight_delays.5.0.bin ]] || \
  die "El entrenamiento terminó sin generar el modelo Random Forest."

printf '%s\n' 'Modelo entrenado correctamente.'
