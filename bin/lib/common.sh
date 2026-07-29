#!/usr/bin/env bash

# Shared helpers for Hive and orchestration scripts.
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

APP_DB="${APP_DB:-gmall}"
HIVE_BIN="${HIVE_BIN:-hive}"
HADOOP_BIN="${HADOOP_BIN:-hadoop}"
PYTHON_BIN="${PYTHON_BIN:-python}"
DATAX_HOME="${DATAX_HOME:-/opt/module/datax}"
MAXWELL_HOME="${MAXWELL_HOME:-/opt/module/maxwell}"
GMALL_SOURCE_DB="${GMALL_SOURCE_DB:-gmall}"
HDFS_ORIGIN_ROOT="${HDFS_ORIGIN_ROOT:-/origin_data/gmall}"
HDFS_WAREHOUSE_ROOT="${HDFS_WAREHOUSE_ROOT:-/warehouse/gmall}"
DATAX_IMPORT_DIR="${DATAX_IMPORT_DIR:-${DATAX_HOME}/job/import}"
DATAX_EXPORT_DIR="${DATAX_EXPORT_DIR:-${DATAX_HOME}/job/export}"
REPORT_DATABASE="${REPORT_DATABASE:-gmall_report}"

if [[ -f "${PROJECT_ROOT}/conf/project.env" ]]; then
  # shellcheck source=/dev/null
  source "${PROJECT_ROOT}/conf/project.env"
fi

resolve_date() {
  local requested_date="${1:-}"
  if [[ -n "${requested_date}" ]]; then
    date -d "${requested_date}" +%F
  else
    date -d '-1 day' +%F
  fi
}

require_selector() {
  local selector="${1:-}"
  if [[ -z "${selector}" ]]; then
    echo "Usage: $0 <task|all> [YYYY-MM-DD]" >&2
    exit 64
  fi
}

run_hive_file() {
  local sql_file="$1"
  local do_date="$2"
  echo "[Hive] ${sql_file} (app=${APP_DB}, dt=${do_date})"
  "${HIVE_BIN}" --hivevar app="${APP_DB}" --hivevar dt="${do_date}" -f "${sql_file}"
}

run_sql_group() {
  local sql_dir="$1"
  local selector="$2"
  local do_date="$3"

  if [[ "${selector}" == "all" ]]; then
    local sql_file
    while IFS= read -r sql_file; do
      run_hive_file "${sql_file}" "${do_date}"
    done < <(find "${sql_dir}" -maxdepth 1 -type f -name '*.sql' -print | sort)
    return
  fi

  local sql_file="${sql_dir}/${selector}.sql"
  if [[ ! -f "${sql_file}" ]]; then
    echo "Unknown SQL task: ${selector} (expected ${sql_file} or all)" >&2
    exit 64
  fi
  run_hive_file "${sql_file}" "${do_date}"
}

run_stage() {
  echo "[Stage] $*"
  if [[ -f "$1" ]]; then
    local script="$1"
    shift
    bash "${script}" "$@"
  else
    "$@"
  fi
}
