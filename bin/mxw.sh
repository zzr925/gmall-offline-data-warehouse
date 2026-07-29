#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

is_running() {
  pgrep -f 'com.zendesk.maxwell.Maxwell' >/dev/null
}

case "${1:-}" in
  start)
    if is_running; then
      echo 'Maxwell is already running'
    else
      "${MAXWELL_HOME}/bin/maxwell" --config "${MAXWELL_HOME}/config.properties" --daemon
    fi
    ;;
  stop)
    if is_running; then
      pkill -f 'com.zendesk.maxwell.Maxwell'
    else
      echo 'Maxwell is not running'
    fi
    ;;
  restart)
    bash "$0" stop
    bash "$0" start
    ;;
  *)
    echo "Usage: $0 <start|stop|restart>" >&2
    exit 64
    ;;
esac
