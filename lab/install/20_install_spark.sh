#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common_install.sh"

install_require_command curl
install_require_command tar
install_require_command java

SPARK_VERSION="${SPARK_VERSION:-4.1.1}"
distribution="spark-${SPARK_VERSION}-bin-hadoop3"
archive_name="${distribution}.tgz"
archive_path="${INSTALL_CACHE_DIR}/${archive_name}"
download_url="https://archive.apache.org/dist/spark/spark-${SPARK_VERSION}/${archive_name}"

download_file "${download_url}" "${archive_path}"
verify_sha512 "${archive_path}" "${download_url}.sha512"
install_archive \
  "${archive_path}" \
  "${distribution}" \
  "${INSTALL_TOOLS_DIR}/spark-${SPARK_VERSION}" \
  "${INSTALL_TOOLS_DIR}/spark"

printf 'Spark %s instalado en %s\n' "${SPARK_VERSION}" "${INSTALL_TOOLS_DIR}/spark"
printf '%s\n' 'Vuelve a ejecutar ./lab/00_check_environment.sh.'
