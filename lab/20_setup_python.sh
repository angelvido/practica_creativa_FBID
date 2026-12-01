#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_command python3
cd "${PROJECT_HOME}" || die "No se puede entrar en ${PROJECT_HOME}."

if [[ ! -d env ]]; then
  printf '%s\n' 'Creando entorno virtual Python...'
  python3 -m venv env
fi

source env/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt

printf '%s\n' 'Entorno Python preparado correctamente.'
