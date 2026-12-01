#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_command sbt

printf '%s\n' 'Compilando el predictor Scala...'
(cd "${PROJECT_HOME}/flight_prediction" && sbt package)

jar_path="$(find "${PROJECT_HOME}/flight_prediction/target/scala-2.13" -maxdepth 1 -name 'flight_prediction_2.13-*.jar' -print -quit 2>/dev/null || true)"
[[ -n "${jar_path}" ]] || die "SBT terminó sin generar el JAR del predictor."

printf 'Predictor compilado: %s\n' "${jar_path}"
