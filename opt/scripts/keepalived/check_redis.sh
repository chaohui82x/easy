#!/usr/bin/env bash
APP_NAME=redis
. /opt/scripts/keepalived/lib.sh
. /opt/scripts/redis/redis_cmd.sh
check() {
  if service_active "${REDIS_SERVICE:-redis}" && run_timeout 3 "${redis_cmd[@]}" ping 2>/dev/null | grep -qw PONG; then
    log info "redis service and ping ok"
    finish 0
  fi
  if within_grace "/tmp/${APP_NAME}_start_time" "${REDIS_RESTART_GRACE:-10}"; then
    log warn "redis is in startup grace window"
    finish 0
  fi
  log error "redis health check failed"
  finish 1
}
with_lock "check_${APP_NAME}" check
