#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_command curl
cd "${PROJECT_HOME}" || die "No se puede entrar en ${PROJECT_HOME}."

if [[ -f data/simple_flight_delay_features.jsonl.bz2 && \
      -f data/origin_dest_distances.jsonl ]]; then
  printf '%s\n' 'Los datos ya están descargados.'
  exit 0
fi

printf '%s\n' 'Descargando datos de vuelos y distancias...'
./resources/download_data.sh

[[ -s data/simple_flight_delay_features.jsonl.bz2 ]] || \
  die "No se descargó el dataset de vuelos."
[[ -s data/origin_dest_distances.jsonl ]] || \
  die "No se descargaron las distancias."

printf '%s\n' 'Datos descargados correctamente.'
