#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

[[ -f "${PROJECT_HOME}/env/bin/activate" ]] || \
  die "No existe env/. Ejecuta primero ./lab/20_setup_python.sh."

source "${PROJECT_HOME}/env/bin/activate"
cd "${PROJECT_HOME}/resources/web" || die "No se encuentra resources/web."

printf '%s\n' 'Web: http://localhost:5001/flights/delays/predict_kafka'
exec python predict_flask.py
