#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

do_date="$(resolve_date "${1:-}")"

# Incremental MySQL changes must have been collected continuously by Maxwell and Flume
# before this batch workflow starts. This script handles the daily Hive processing path.
run_stage "${SCRIPT_DIR}/mysql_to_hdfs_full.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/hdfs_to_ods_db.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/hdfs_to_ods_log.sh" "${do_date}"
run_stage "${SCRIPT_DIR}/ods_to_dim.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/ods_to_dwd.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/dwd_to_dws_1d.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/dws_1d_to_dws_td.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/dws_1d_to_dws_nd.sh" all "${do_date}"
run_stage "${SCRIPT_DIR}/dws_to_ads.sh" all "${do_date}"

if [[ "${GMALL_SKIP_EXPORT:-0}" != "1" ]]; then
  run_stage "${SCRIPT_DIR}/hdfs_to_mysql.sh" all
fi

run_stage "${SCRIPT_DIR}/verify.sh" "${do_date}"
