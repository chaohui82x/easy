#!/usr/bin/env bash
APP_NAME=tomcat
. /opt/scripts/keepalived/lib.sh
check() {
  if pgrep -f "${TOMCAT_PROCESS_PATTERN:-tomcat-rms}" >/dev/null && http_ok "${TOMCAT_HEALTH_URL}" 2; then
    log info "tomcat pid and http health ok"
    finish 0
  fi
  if within_grace "/tmp/${APP_NAME}_start_time" "${TOMCAT_RESTART_GRACE:-300}"; then
    log warn "tomcat is in startup grace window"
    finish 0
  fi
  log error "tomcat health check failed"
  finish 1
}
with_lock "check_${APP_NAME}" check
