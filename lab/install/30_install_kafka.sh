#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common_install.sh"

install_require_command curl
install_require_command tar
install_require_command java

KAFKA_VERSION="${KAFKA_VERSION:-4.2.0}"
SCALA_VERSION="${SCALA_VERSION:-2.13}"
distribution="kafka_${SCALA_VERSION}-${KAFKA_VERSION}"
archive_name="${distribution}.tgz"
archive_path="${INSTALL_CACHE_DIR}/${archive_name}"
download_url="https://archive.apache.org/dist/kafka/${KAFKA_VERSION}/${archive_name}"

download_file "${download_url}" "${archive_path}"
verify_sha512 "${archive_path}" "${download_url}.sha512"
install_archive \
  "${archive_path}" \
  "${distribution}" \
  "${INSTALL_TOOLS_DIR}/kafka-${KAFKA_VERSION}" \
  "${INSTALL_TOOLS_DIR}/kafka"

printf 'Kafka %s instalado en %s\n' "${KAFKA_VERSION}" "${INSTALL_TOOLS_DIR}/kafka"
printf '%s\n' 'Vuelve a ejecutar ./lab/00_check_environment.sh.'
