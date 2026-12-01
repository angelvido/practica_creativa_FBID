#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common_install.sh"

install_require_command curl
install_require_command tar

SBT_VERSION="${SBT_VERSION:-1.13.1}"
archive_name="sbt-${SBT_VERSION}.tgz"
archive_path="${INSTALL_CACHE_DIR}/${archive_name}"
download_url="https://github.com/sbt/sbt/releases/download/v${SBT_VERSION}/${archive_name}"

download_file "${download_url}" "${archive_path}"
verify_sha256 "${archive_path}" "${download_url}.sha256"
install_archive \
  "${archive_path}" \
  sbt \
  "${INSTALL_TOOLS_DIR}/sbt-${SBT_VERSION}" \
  "${INSTALL_TOOLS_DIR}/sbt"

printf 'SBT %s instalado en %s\n' "${SBT_VERSION}" "${INSTALL_TOOLS_DIR}/sbt"
printf '%s\n' 'Vuelve a ejecutar ./lab/00_check_environment.sh.'
