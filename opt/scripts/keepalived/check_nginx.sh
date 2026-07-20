#!/usr/bin/env bash
APP_NAME=nginx
. /opt/scripts/keepalived/lib.sh
check() {
  if service_active "${NGINX_SERVICE:-nginx}"; then
    log info "nginx service active"
    finish 0
  fi
  if within_grace "/tmp/${APP_NAME}_start_time" "${NGINX_RESTART_GRACE:-10}"; then
    log warn "nginx is in startup grace window"
    finish 0
  fi
  log error "nginx health check failed"
  finish 1
}
with_lock "check_${APP_NAME}" check
