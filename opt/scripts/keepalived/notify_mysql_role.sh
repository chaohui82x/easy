#!/usr/bin/env bash
APP_NAME=mysql-role
. /opt/scripts/keepalived/lib.sh
. /opt/scripts/mysql/mysql_cmd.sh
role=${1:?usage: notify_mysql_role.sh master|backup|fault}
apply_role() {
  case "$role" in
    master) log info "promote mysql writable"; run_timeout 5 "${mysql_cmd[@]}" -e 'STOP SLAVE; SET GLOBAL read_only=OFF; SET GLOBAL super_read_only=OFF;' ;;
    backup|fault|stop) log info "demote mysql read-only"; run_timeout 5 "${mysql_cmd[@]}" -e 'SET GLOBAL super_read_only=ON; SET GLOBAL read_only=ON; START SLAVE;' ;;
    *) log error "invalid role=$role"; finish 2 ;;
  esac
}
with_lock notify_mysql_role apply_role
finish 0
