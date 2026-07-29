#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

do_date="$(resolve_date "${1:-}")"
run_sql_group "${PROJECT_ROOT}/sql/checks" all "${do_date}"
