#!/usr/bin/env bash
APP_NAME=redis-role
. /opt/scripts/keepalived/lib.sh
. /opt/scripts/redis/redis_cmd.sh
role=${1:?usage: notify_redis_role.sh master|backup|fault}
apply_role() {
  case "$role" in
    master) log info "promote redis master"; run_timeout 5 "${redis_cmd[@]}" SLAVEOF NO ONE ;;
    backup|fault|stop) peer_ip=$(getent hosts "${REDIS_PEER_HOST}" | awk 'NR==1{print $1}'); [ -n "$peer_ip" ] || { log error "cannot resolve REDIS_PEER_HOST=${REDIS_PEER_HOST}"; finish 1; }; log info "replicate from ${peer_ip}:${REDIS_PEER_PORT}"; run_timeout 5 "${redis_cmd[@]}" SLAVEOF "$peer_ip" "${REDIS_PEER_PORT}" ;;
    *) log error "invalid role=$role"; finish 2 ;;
  esac
}
with_lock notify_redis_role apply_role
finish 0
