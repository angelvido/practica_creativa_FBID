#!/usr/bin/env bash

environment_lab_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
environment_project_home="$(cd "${environment_lab_dir}/.." && pwd)"
environment_tools_dir="${environment_project_home}/.tools"

if [[ -x "${environment_tools_dir}/java/bin/java" ]]; then
  export JAVA_HOME="${environment_tools_dir}/java"
  export PATH="${JAVA_HOME}/bin:${PATH}"
fi

if [[ -x "${environment_tools_dir}/spark/bin/spark-submit" ]]; then
  export SPARK_HOME="${environment_tools_dir}/spark"
  export PATH="${SPARK_HOME}/bin:${PATH}"
fi

if [[ -x "${environment_tools_dir}/sbt/bin/sbt" ]]; then
  export SBT_HOME="${environment_tools_dir}/sbt"
  export PATH="${SBT_HOME}/bin:${PATH}"
fi

if [[ -x "${environment_tools_dir}/kafka/bin/kafka-server-start.sh" ]]; then
  export KAFKA_HOME="${environment_tools_dir}/kafka"
  export PATH="${KAFKA_HOME}/bin:${PATH}"
fi

unset environment_lab_dir environment_project_home environment_tools_dir
