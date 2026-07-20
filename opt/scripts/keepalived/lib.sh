#!/usr/bin/env bash
set -Eeuo pipefail

APP_NAME=${APP_NAME:-keepalived}
ENV_FILE=${KEEPALIVED_ENV_FILE:-/opt/scripts/keepalived/keepalived.env}
[ -r "$ENV_FILE" ] && # shellcheck disable=SC1090
  . "$ENV_FILE"
LOG_DIR=${LOG_DIR:-/var/log/geekplus/keepalived}
LOCK_DIR=${LOCK_DIR:-/run/geekplus/keepalived}
STATE_DIR=${STATE_DIR:-/run/geekplus/keepalived/state}
mkdir -p "$LOG_DIR" "$LOCK_DIR" "$STATE_DIR"
LOG_FILE="$LOG_DIR/keepalived_${APP_NAME}_$(date +%F).log"
exec >>"$LOG_FILE" 2>&1
START_MS=$(($(date +%s%N) / 1000000))

log() { local level=$1; shift; printf '%s %s [%s] %s %s L%s: %s\n' "$(date '+%F %T%z')" "${HOSTNAME:-unknown}" "$level" "$APP_NAME" "${0##*/}" "${BASH_LINENO[0]:-0}" "$*"; }
finish() { local rc=$1; local end_ms; end_ms=$(($(date +%s%N) / 1000000)); log info "exit=$rc cost_ms=$((end_ms - START_MS))"; exit "$rc"; }
run_timeout() { local seconds=$1; shift; timeout --preserve-status "$seconds" "$@"; }
with_lock() { local name=$1; shift; exec 9>"$LOCK_DIR/${name}.lock"; flock -n 9 || { log warn "skip: ${name} is already running"; finish 0; }; "$@"; }
within_grace() { local file=$1 seconds=$2; [ -s "$file" ] || return 1; local ts now age; ts=$(cat "$file" 2>/dev/null || true); [[ $ts =~ ^[0-9]+$ ]] || return 1; now=$(date +%s); age=$((now - ts)); log info "start_timestamp=$ts current_timestamp=$now age=${age}s grace=${seconds}s"; [ "$age" -lt "$seconds" ]; }
service_active() { systemctl is-active --quiet "$1"; }
http_ok() { local url=$1 timeout_s=$2; curl -fsS --connect-timeout "$timeout_s" --max-time "$timeout_s" "$url" >/dev/null; }
