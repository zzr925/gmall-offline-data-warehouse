#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

readonly INCREMENTAL_TABLES=(
  cart_info comment_info coupon_use favor_info order_detail order_detail_activity order_detail_coupon
  order_info order_refund_info order_status_log payment_info refund_payment user_info
)

bootstrap_table() {
  local table="$1"
  "${MAXWELL_HOME}/bin/maxwell-bootstrap" --database "${GMALL_SOURCE_DB}" --table "${table}" --config "${MAXWELL_HOME}/config.properties"
}

selector="${1:-}"
require_selector "${selector}"
if [[ "${selector}" == "all" ]]; then
  for table in "${INCREMENTAL_TABLES[@]}"; do
    bootstrap_table "${table}"
  done
else
  bootstrap_table "${selector}"
fi
