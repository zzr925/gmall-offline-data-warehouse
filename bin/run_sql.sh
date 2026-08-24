#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

usage() {
  echo "Usage: $0 <dim|dwd|dws|ads> <mode> <task|all> [YYYY-MM-DD]" >&2
  echo "Modes: dim/dwd=daily|init; dws=daily_1d|daily_nd|daily_td|init_td; ads=daily" >&2
  exit 64
}

layer="${1:-}"
mode="${2:-}"
task="${3:-}"
do_date="$(resolve_date "${4:-}")"

[[ -n "${layer}" && -n "${mode}" && -n "${task}" ]] || usage
sql_dir="${PROJECT_ROOT}/sql/${layer}/${mode}"
[[ -d "${sql_dir}" ]] || usage
run_sql_group "${sql_dir}" "${task}" "${do_date}"
