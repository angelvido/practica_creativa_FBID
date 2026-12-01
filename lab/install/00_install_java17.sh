#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common_install.sh"

install_require_command curl
install_require_command tar
install_require_command python3

case "$(uname -m)" in
  x86_64 | amd64)
    adoptium_architecture=x64
    ;;
  aarch64 | arm64)
    adoptium_architecture=aarch64
    ;;
  *)
    install_die "Arquitectura no soportada: $(uname -m)."
    ;;
esac

case "$(uname -s)" in
  Linux)
    adoptium_os=linux
    ;;
  Darwin)
    adoptium_os=mac
    ;;
  *)
    install_die "Sistema no soportado: $(uname -s)."
    ;;
esac

metadata_url="https://api.adoptium.net/v3/assets/latest/17/hotspot?architecture=${adoptium_architecture}&image_type=jdk&os=${adoptium_os}&vendor=eclipse"
metadata_file="${INSTALL_CACHE_DIR}/adoptium-java17-${adoptium_os}-${adoptium_architecture}.json"
curl --fail --silent --show-error --location --output "${metadata_file}.part" "${metadata_url}"
mv "${metadata_file}.part" "${metadata_file}"

package_metadata="$(python3 - "${metadata_file}" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as metadata_file:
    assets = json.load(metadata_file)

package = assets[0]["binary"]["package"]
print(package["link"])
print(package["checksum"])
PY
)"
download_url="$(printf '%s\n' "${package_metadata}" | sed -n '1p')"
expected_checksum="$(printf '%s\n' "${package_metadata}" | sed -n '2p')"
[[ -n "${download_url}" && -n "${expected_checksum}" ]] || \
  install_die "Adoptium no devolvió una descarga y checksum para Java 17."

archive_name="$(basename "${download_url%%\?*}")"
archive_path="${INSTALL_CACHE_DIR}/${archive_name}"

download_file "${download_url}" "${archive_path}"
verify_sha256_value "${archive_path}" "${expected_checksum}"

temporary_directory="$(mktemp -d "${INSTALL_TOOLS_DIR}/java-extract.XXXXXX")"
tar -xzf "${archive_path}" -C "${temporary_directory}"
extracted_directory="$(find "${temporary_directory}" -mindepth 1 -maxdepth 1 -type d -print -quit)"
[[ -n "${extracted_directory}" ]] || install_die "No se encontró el JDK dentro del archivo descargado."

rm -rf "${INSTALL_TOOLS_DIR}/java-17"
mv "${extracted_directory}" "${INSTALL_TOOLS_DIR}/java-17"
rm -rf "${temporary_directory}"
ln -sfn java-17 "${INSTALL_TOOLS_DIR}/java"

printf 'Java instalado en %s\n' "${INSTALL_TOOLS_DIR}/java"
"${INSTALL_TOOLS_DIR}/java/bin/java" -version
printf '%s\n' 'Vuelve a ejecutar ./lab/00_check_environment.sh.'
