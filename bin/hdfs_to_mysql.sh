#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

readonly ADS_TABLES=(
  ads_coupon_stats ads_new_order_user_stats ads_order_by_province ads_order_continuously_user_count
  ads_order_stats_by_cate ads_order_stats_by_tm ads_order_to_pay_interval_avg ads_page_path
  ads_repeat_purchase_by_tm ads_sku_cart_num_top3_by_cate ads_sku_favor_count_top3_by_tm
  ads_traffic_stats_by_channel ads_user_action ads_user_change ads_user_retention ads_user_stats
)

remove_empty_files() {
  local export_dir="$1"
  if ! "${HADOOP_BIN}" fs -test -e "${export_dir}"; then
    echo "Missing ADS export directory: ${export_dir}" >&2
    exit 66
  fi
  while IFS= read -r file; do
    [[ -z "${file}" ]] || "${HADOOP_BIN}" fs -rm -f "${file}"
  done < <("${HADOOP_BIN}" fs -find "${export_dir}" -type f -size 0)
}

export_table() {
  local table="$1"
  local export_dir="${HDFS_WAREHOUSE_ROOT}/ads/${table}"
  local job_file="${DATAX_EXPORT_DIR}/${REPORT_DATABASE}.${table}.json"
  [[ -f "${job_file}" ]] || { echo "Missing DataX export job: ${job_file}" >&2; exit 66; }
  remove_empty_files "${export_dir}"
  echo "[DataX export] ${export_dir} -> ${REPORT_DATABASE}.${table}"
  "${PYTHON_BIN}" "${DATAX_HOME}/bin/datax.py" -p "-Dexportdir=${export_dir}" "${job_file}"
}

selector="${1:-}"
require_selector "${selector}"

if [[ "${selector}" == "all" ]]; then
  for table in "${ADS_TABLES[@]}"; do
    export_table "${table}"
  done
else
  valid=false
  for table in "${ADS_TABLES[@]}"; do
    [[ "${table}" == "${selector}" ]] && valid=true
  done
  "${valid}" || { echo "Unknown ADS table: ${selector}" >&2; exit 64; }
  export_table "${selector}"
fi
