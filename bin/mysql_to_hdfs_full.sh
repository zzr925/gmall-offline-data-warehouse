#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

readonly FULL_TABLES=(
  activity_info activity_rule base_category1 base_category2 base_category3 base_dic
  base_province base_region base_trademark cart_info coupon_info sku_attr_value sku_info
  sku_sale_attr_value spu_info promotion_pos promotion_refer
)

reset_target_dir() {
  local target_dir="$1"
  case "${target_dir}" in
    "${HDFS_ORIGIN_ROOT}"/*) ;;
    *) echo "Refusing to reset a path outside HDFS_ORIGIN_ROOT: ${target_dir}" >&2; exit 64 ;;
  esac
  "${HADOOP_BIN}" fs -rm -r -f "${target_dir}" >/dev/null 2>&1 || true
  "${HADOOP_BIN}" fs -mkdir -p "${target_dir}"
}

import_table() {
  local table="$1"
  local do_date="$2"
  local target_dir="${HDFS_ORIGIN_ROOT}/db/${table}_full/${do_date}"
  local job_file="${DATAX_IMPORT_DIR}/${GMALL_SOURCE_DB}.${table}.json"

  [[ -f "${job_file}" ]] || { echo "Missing DataX import job: ${job_file}" >&2; exit 66; }
  reset_target_dir "${target_dir}"
  echo "[DataX import] ${table} -> ${target_dir}"
  "${PYTHON_BIN}" "${DATAX_HOME}/bin/datax.py" -p "-Dtargetdir=${target_dir}" "${job_file}"
}

selector="${1:-}"
require_selector "${selector}"
do_date="$(resolve_date "${2:-}")"

if [[ "${selector}" == "all" ]]; then
  for table in "${FULL_TABLES[@]}"; do
    import_table "${table}" "${do_date}"
  done
else
  valid=false
  for table in "${FULL_TABLES[@]}"; do
    [[ "${table}" == "${selector}" ]] && valid=true
  done
  "${valid}" || { echo "Unknown full-load table: ${selector}" >&2; exit 64; }
  import_table "${selector}" "${do_date}"
fi
