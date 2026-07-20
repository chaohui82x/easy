#!/usr/bin/env bash
set -Eeuo pipefail
. /etc/profile >/dev/null 2>&1 || true
encrypted_password=${encrypted_password:-}
plaintext_password=${plaintext_password:-}
redis_bin=${redis_bin:-/usr/local/bin/redis-cli}
if [ -n "$encrypted_password" ]; then
  redis_cmd=(/opt/scripts/passwordtool exec "$redis_bin" -a "[${encrypted_password}]")
elif [ -n "$plaintext_password" ]; then
  redis_cmd=(/opt/scripts/passwordtool exec "$redis_bin" -a "$plaintext_password")
else
  redis_cmd=("$redis_bin")
fi
