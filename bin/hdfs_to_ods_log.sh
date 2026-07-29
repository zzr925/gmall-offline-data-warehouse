#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

do_date="$(resolve_date "${1:-}")"
input_dir="${HDFS_ORIGIN_ROOT}/log/topic_log/${do_date}"

if ! "${HADOOP_BIN}" fs -test -e "${input_dir}"; then
  echo "Missing behavior-log directory: ${input_dir}" >&2
  exit 66
fi

echo "[ODS log load] ${input_dir} -> ${APP_DB}.ods_log_inc (dt=${do_date})"
"${HIVE_BIN}" -e "LOAD DATA INPATH '${input_dir}' OVERWRITE INTO TABLE ${APP_DB}.ods_log_inc PARTITION(dt='${do_date}');"
