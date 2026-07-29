#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

readonly ODS_TABLES=(
  ods_activity_info_full ods_activity_rule_full ods_base_category1_full ods_base_category2_full
  ods_base_category3_full ods_base_dic_full ods_base_province_full ods_base_region_full
  ods_base_trademark_full ods_cart_info_full ods_coupon_info_full ods_sku_attr_value_full
  ods_sku_info_full ods_sku_sale_attr_value_full ods_spu_info_full ods_promotion_pos_full
  ods_promotion_refer_full ods_cart_info_inc ods_comment_info_inc ods_coupon_use_inc
  ods_favor_info_inc ods_order_detail_inc ods_order_detail_activity_inc ods_order_detail_coupon_inc
  ods_order_info_inc ods_order_refund_info_inc ods_order_status_log_inc ods_payment_info_inc
  ods_refund_payment_inc ods_user_info_inc
)

load_table() {
  local table="$1"
  local do_date="$2"
  local source_name="${table#ods_}"
  local input_dir="${HDFS_ORIGIN_ROOT}/db/${source_name}/${do_date}"

  if ! "${HADOOP_BIN}" fs -test -e "${input_dir}"; then
    echo "[Skip] source directory is not available: ${input_dir}" >&2
    return
  fi

  echo "[ODS load] ${input_dir} -> ${APP_DB}.${table} (dt=${do_date})"
  "${HIVE_BIN}" -e "LOAD DATA INPATH '${input_dir}' OVERWRITE INTO TABLE ${APP_DB}.${table} PARTITION(dt='${do_date}');"
}

selector="${1:-}"
require_selector "${selector}"
do_date="$(resolve_date "${2:-}")"

if [[ "${selector}" == "all" ]]; then
  for table in "${ODS_TABLES[@]}"; do
    load_table "${table}" "${do_date}"
  done
else
  valid=false
  for table in "${ODS_TABLES[@]}"; do
    [[ "${table}" == "${selector}" ]] && valid=true
  done
  "${valid}" || { echo "Unknown ODS table: ${selector}" >&2; exit 64; }
  load_table "${selector}" "${do_date}"
fi
