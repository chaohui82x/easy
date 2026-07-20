#!/usr/bin/env bash
APP_NAME=${2:-havip}
. /opt/scripts/keepalived/lib.sh
ACTION=${1:?usage: aliyun_havip.sh master|backup|fault <app> <havip-id>}
HAVIP_ID=${3:?usage: aliyun_havip.sh master|backup|fault <app> <havip-id>}
aliyun_cli=${ALIYUN_CLI:-/usr/local/bin/aliyun}
cli_timeout=${ALIYUN_CLI_TIMEOUT:-20}

metadata() { curl -fsS --connect-timeout 1 --max-time 2 "http://100.100.100.200/latest/meta-data/$1"; }
instance_id=${ECS_INSTANCE_ID:-$(metadata instance-id 2>/dev/null || true)}
region_id=${ALIYUN_REGION_ID:-$(metadata region-id 2>/dev/null || true)}
[ -n "$instance_id" ] || { log error "cannot resolve ECS instance id"; finish 1; }
[ -n "$region_id" ] || { log error "cannot resolve Alibaba Cloud region id"; finish 1; }

aliyun_call() {
  run_timeout "$cli_timeout" "$aliyun_cli" vpc "$@" --RegionId "$region_id"
}
become_master() {
  log info "associate havip=${HAVIP_ID} to instance=${instance_id}"
  aliyun_call AssociateHaVip --HaVipId "$HAVIP_ID" --InstanceId "$instance_id" >/tmp/${APP_NAME}_havip_associate.out
  cp /tmp/${APP_NAME}_havip_associate.out "$STATE_DIR/${APP_NAME}.master.last" 2>/dev/null || true
}
leave_master() {
  log info "unassociate havip=${HAVIP_ID} from instance=${instance_id}"
  aliyun_call UnassociateHaVip --HaVipId "$HAVIP_ID" --InstanceId "$instance_id" >/tmp/${APP_NAME}_havip_unassociate.out || log warn "unassociate returned non-zero; continuing for idempotent notify"
}
case "$ACTION" in
  master) with_lock "notify_${APP_NAME}" become_master ;;
  backup|fault|stop) with_lock "notify_${APP_NAME}" leave_master ;;
  *) log error "invalid action=$ACTION"; finish 2 ;;
esac
finish 0
