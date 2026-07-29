#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

do_date="$(resolve_date "${1:-}")"

run_stage "${SCRIPT_DIR}/bootstrap_schema.sh"
run_stage "${SCRIPT_DIR}/mysql_to_hdfs_full.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/hdfs_to_ods_db.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/hdfs_to_ods_log.sh" "${do_date}"
run_stage "${SCRIPT_DIR}/ods_to_dim_init.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/ods_to_dwd_init.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/dwd_to_dws_1d.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/dws_1d_to_dws_td_init.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/dws_1d_to_dws_nd.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/dws_to_ads.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/hdfs_to_mysql.sh" all
run_stage "${SCRIPT_DIR}/verify.sh" "${do_date}"
