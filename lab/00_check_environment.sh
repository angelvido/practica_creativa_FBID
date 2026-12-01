#!/usr/bin/env bash

set -u
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

failed=0

check_command() {
  local command_name="$1"
  local install_hint="${2:-}"
  if command -v "${command_name}" >/dev/null 2>&1; then
    printf 'OK    %-18s %s\n' "${command_name}" "$(command -v "${command_name}")"
  else
    printf 'FALTA %-18s\n' "${command_name}"
    if [[ -n "${install_hint}" ]]; then
      printf '      Instala con: %s\n' "${install_hint}"
    fi
    failed=1
  fi
}

printf '%s\n' "Proyecto: ${PROJECT_HOME}"
printf '%s\n' '--- Herramientas ---'
check_command java
check_command python3
check_command pip3
check_command spark-submit './lab/install/20_install_spark.sh'
check_command sbt './lab/install/10_install_sbt.sh'
check_command mongod
check_command mongoimport
check_command curl

if kafka_home="$(find_kafka_home 2>/dev/null)"; then
  printf 'OK    %-18s %s\n' 'Kafka' "${kafka_home}"
else
  printf 'FALTA %-18s\n' 'Kafka'
  printf '%s\n' '      Instala con: ./lab/install/30_install_kafka.sh'
  printf '%s\n' '      O define KAFKA_HOME si ya está instalado fuera del proyecto.'
  failed=1
fi

printf '%s\n' '--- Versiones ---'
java -version 2>&1 | sed -n '1p' || true
python3 --version 2>&1 || true
if command -v spark-submit >/dev/null 2>&1; then
  spark-submit --version 2>&1 | sed -n '1,3p' || true
fi
if command -v sbt >/dev/null 2>&1; then
  sbt --version 2>&1 | sed -n '1,2p' || true
fi

printf '%s\n' '--- Artefactos ---'
for artifact in \
  data/simple_flight_delay_features.jsonl.bz2 \
  data/origin_dest_distances.jsonl \
  models/spark_random_forest_classifier.flight_delays.5.0.bin; do
  if [[ -e "${PROJECT_HOME}/${artifact}" ]]; then
    printf 'OK    %s\n' "${artifact}"
  else
    printf 'FALTA %s\n' "${artifact}"
  fi
done

jar_path="$(find "${PROJECT_HOME}/flight_prediction/target/scala-2.13" -maxdepth 1 -name 'flight_prediction_2.13-*.jar' -print -quit 2>/dev/null || true)"
if [[ -n "${jar_path}" ]]; then
  printf 'OK    %s\n' "${jar_path#"${PROJECT_HOME}"/}"
else
  printf 'FALTA JAR del predictor (ejecuta lab/01_prepare_once.sh).\n'
fi

if [[ "${failed}" -ne 0 ]]; then
  exit 1
fi
