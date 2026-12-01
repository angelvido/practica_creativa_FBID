#!/usr/bin/env bash

set -euo pipefail

INSTALL_LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALL_PROJECT_HOME="$(cd "${INSTALL_LAB_DIR}/.." && pwd)"
INSTALL_TOOLS_DIR="${INSTALL_PROJECT_HOME}/.tools"
INSTALL_CACHE_DIR="${INSTALL_TOOLS_DIR}/downloads"

mkdir -p "${INSTALL_TOOLS_DIR}" "${INSTALL_CACHE_DIR}"

install_die() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

install_require_command() {
  command -v "$1" >/dev/null 2>&1 || install_die "Se necesita '$1'."
}

download_file() {
  local url="$1"
  local destination="$2"

  if [[ -s "${destination}" ]]; then
    printf 'Ya existe: %s\n' "${destination}"
    return
  fi

  printf 'Descargando %s\n' "${url}"
  curl --fail --location --retry 3 --output "${destination}.part" "${url}"
  mv "${destination}.part" "${destination}"
}

verify_sha512() {
  local archive="$1"
  local checksum_url="$2"
  local checksum_file="${archive}.sha512"
  local expected
  local actual

  download_file "${checksum_url}" "${checksum_file}"
  if grep -q ':' "${checksum_file}"; then
    expected="$(sed '1s/^[^:]*://' "${checksum_file}" | tr -cd '[:xdigit:]')"
  else
    expected="$(grep -Eo '[[:xdigit:]]{128}' "${checksum_file}" | head -n 1)"
  fi
  [[ -n "${expected}" ]] || install_die "No se pudo leer el SHA-512 de ${checksum_file}."

  if command -v sha512sum >/dev/null 2>&1; then
    actual="$(sha512sum "${archive}" | awk '{print $1}')"
  elif command -v shasum >/dev/null 2>&1; then
    actual="$(shasum -a 512 "${archive}" | awk '{print $1}')"
  else
    install_die "No se encuentra sha512sum ni shasum."
  fi

  actual="$(printf '%s' "${actual}" | tr '[:upper:]' '[:lower:]')"
  expected="$(printf '%s' "${expected}" | tr '[:upper:]' '[:lower:]')"
  [[ "${actual}" == "${expected}" ]] || install_die "SHA-512 incorrecto para ${archive}."
  printf 'Checksum correcto: %s\n' "$(basename "${archive}")"
}

verify_sha256() {
  local archive="$1"
  local checksum_url="$2"
  local checksum_file="${archive}.sha256"
  local expected
  local actual

  download_file "${checksum_url}" "${checksum_file}"
  if grep -q ':' "${checksum_file}"; then
    expected="$(sed '1s/^[^:]*://' "${checksum_file}" | tr -cd '[:xdigit:]')"
  else
    expected="$(grep -Eo '[[:xdigit:]]{64}' "${checksum_file}" | head -n 1)"
  fi
  [[ -n "${expected}" ]] || install_die "No se pudo leer el SHA-256 de ${checksum_file}."

  if command -v sha256sum >/dev/null 2>&1; then
    actual="$(sha256sum "${archive}" | awk '{print $1}')"
  elif command -v shasum >/dev/null 2>&1; then
    actual="$(shasum -a 256 "${archive}" | awk '{print $1}')"
  else
    install_die "No se encuentra sha256sum ni shasum."
  fi

  actual="$(printf '%s' "${actual}" | tr '[:upper:]' '[:lower:]')"
  expected="$(printf '%s' "${expected}" | tr '[:upper:]' '[:lower:]')"
  [[ "${actual}" == "${expected}" ]] || install_die "SHA-256 incorrecto para ${archive}."
  printf 'Checksum correcto: %s\n' "$(basename "${archive}")"
}

verify_sha256_value() {
  local archive="$1"
  local expected="$2"
  local actual

  if command -v sha256sum >/dev/null 2>&1; then
    actual="$(sha256sum "${archive}" | awk '{print $1}')"
  elif command -v shasum >/dev/null 2>&1; then
    actual="$(shasum -a 256 "${archive}" | awk '{print $1}')"
  else
    install_die "No se encuentra sha256sum ni shasum."
  fi

  actual="$(printf '%s' "${actual}" | tr '[:upper:]' '[:lower:]')"
  expected="$(printf '%s' "${expected}" | tr '[:upper:]' '[:lower:]')"
  [[ "${actual}" == "${expected}" ]] || install_die "SHA-256 incorrecto para ${archive}."
  printf 'Checksum correcto: %s\n' "$(basename "${archive}")"
}

install_archive() {
  local archive="$1"
  local extracted_directory="$2"
  local versioned_target="$3"
  local stable_link="$4"
  local temporary_directory

  temporary_directory="$(mktemp -d "${INSTALL_TOOLS_DIR}/extract.XXXXXX")"
  tar -xzf "${archive}" -C "${temporary_directory}"
  [[ -d "${temporary_directory}/${extracted_directory}" ]] || \
    install_die "El archivo no contiene ${extracted_directory}."

  rm -rf "${versioned_target}"
  mv "${temporary_directory}/${extracted_directory}" "${versioned_target}"
  rm -rf "${temporary_directory}"
  ln -sfn "$(basename "${versioned_target}")" "${stable_link}"
}
