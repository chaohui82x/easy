#!/usr/bin/env bash
APP_NAME=tomcat-role
. /opt/scripts/keepalived/lib.sh
. /opt/scripts/redis/redis_cmd.sh
role=${1:?usage: notify_tomcat_role.sh master|backup|fault}
[ "$role" = master ] || { log info "tomcat $role: no application role action"; finish 0; }
run_timeout 5 "${redis_cmd[@]}" -h cache.geekplus.local -p 6379 SET "${REDIS_SERVICE_KEY:-SERVICE_RMS_HOSTNAME}" "${HOSTNAME}" >/dev/null
log info "published tomcat master hostname to redis key=${REDIS_SERVICE_KEY:-SERVICE_RMS_HOSTNAME}"
finish 0
