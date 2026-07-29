#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

start_date="${1:-}"
end_date="${2:-}"
if [[ -z "${start_date}" || -z "${end_date}" ]]; then
  echo "Usage: $0 <start-date> <end-date>" >&2
  exit 64
fi

current_date="$(date -d "${start_date}" +%F)"
last_date="$(date -d "${end_date}" +%F)"
while [[ "${current_date}" < "${last_date}" || "${current_date}" == "${last_date}" ]]; do
  echo "[Backfill] ${current_date}"
  GMALL_SKIP_EXPORT=1 bash "${SCRIPT_DIR}/run_daily.sh" "${current_date}"
  current_date="$(date -d "${current_date} +1 day" +%F)"
done

run_stage "${SCRIPT_DIR}/hdfs_to_mysql.sh" all
run_stage "${SCRIPT_DIR}/verify.sh" "${last_date}"
