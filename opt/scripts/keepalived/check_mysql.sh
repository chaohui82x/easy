#!/usr/bin/env bash
APP_NAME=mysql
. /opt/scripts/keepalived/lib.sh
. /opt/scripts/mysql/mysql_cmd.sh
check() {
  if run_timeout 5 "${mysqladmin_cmd[@]}" ping 2>/dev/null | grep -qw 'mysqld is alive'; then
    log info "mysqladmin ping ok"
    finish 0
  fi
  if within_grace "/tmp/${APP_NAME}_start_time" "${MYSQL_RESTART_GRACE:-30}"; then
    log warn "mysql is in startup grace window"
    finish 0
  fi
  log error "mysql health check failed"
  finish 1
}
with_lock "check_${APP_NAME}" check
