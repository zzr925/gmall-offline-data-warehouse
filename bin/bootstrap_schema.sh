#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

readonly DDL_FILES=(
  "${PROJECT_ROOT}/sql/00_database.sql"
  "${PROJECT_ROOT}/sql/ods/01_ods_ddl.sql"
  "${PROJECT_ROOT}/sql/dim/01_dim_ddl.sql"
  "${PROJECT_ROOT}/sql/dwd/01_dwd_ddl.sql"
  "${PROJECT_ROOT}/sql/dws/01_dws_ddl.sql"
  "${PROJECT_ROOT}/sql/ads/01_ads_ddl.sql"
)

for sql_file in "${DDL_FILES[@]}"; do
  echo "[DDL] ${sql_file}"
  "${HIVE_BIN}" --hivevar app="${APP_DB}" -f "${sql_file}"
done
