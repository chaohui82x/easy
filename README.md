# Keepalived + Alibaba Cloud HA-VIP production template

This repository provides a two-ECS, four-independent-VIP HA template for MySQL, Redis, Tomcat and Nginx on RHEL/CentOS/Alibaba Cloud Linux 3.

## Design rules

- Health checks only decide whether the local service is eligible for MASTER.
- Role changes are handled only by `notify_master`, `notify_backup`, and `notify_fault` scripts.
- Alibaba Cloud HA-VIP is associated through the VPC API; scripts do not add or delete VIP addresses on the NIC.
- MySQL, Redis, Tomcat and Nginx use four independent `vrrp_instance` blocks and can fail over independently.
- All scripts use one log format, `flock` non-reentry protection, `timeout`, and strict shell error handling.

## Install

1. Copy `opt/scripts` to `/opt/scripts` and `etc/keepalived/keepalived.conf.nodeX` to `/etc/keepalived/keepalived.conf` on the corresponding ECS.
2. Edit `keepalived.env` and both Keepalived configs: replace `havip-*-replace-me`, `eth0`, `10.0.0.1`, and `10.0.0.2`.
3. Configure Alibaba Cloud CLI by ECS RAM role or `aliyun configure`; grant VPC `AssociateHaVip`, `UnassociateHaVip`, and describe permissions.
4. Put service start timestamps in `/tmp/<app>_start_time` during controlled restarts if startup grace is required.
5. Run `keepalived -t -f /etc/keepalived/keepalived.conf`, then enable and start Keepalived.

## Important production notes

Use different `virtual_router_id` values from any other VRRP group in the same L2 domain. `nopreempt` avoids automatic takeover after a recovered node returns; remove it only if preemption is intentionally required. For database correctness, verify replication state and application write routing before enabling automatic MySQL/Redis promotion in production.
