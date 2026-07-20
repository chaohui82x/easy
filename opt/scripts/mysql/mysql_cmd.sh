#!/usr/bin/env bash
set -Eeuo pipefail
. /etc/profile >/dev/null 2>&1 || true
mysql_user=${mysql_user:-root}
encrypted_password=${encrypted_password:-}
plaintext_password=${plaintext_password:-}
if [ -n "$encrypted_password" ]; then
  mysql_cmd=(/opt/scripts/passwordtool exec mysql "-u${mysql_user}" "-p[${encrypted_password}]")
  mysqladmin_cmd=(/opt/scripts/passwordtool exec mysqladmin "-u${mysql_user}" "-p[${encrypted_password}]")
elif [ -n "$plaintext_password" ]; then
  mysql_cmd=(/opt/scripts/passwordtool exec mysql "-u${mysql_user}" "-p${plaintext_password}")
  mysqladmin_cmd=(/opt/scripts/passwordtool exec mysqladmin "-u${mysql_user}" "-p${plaintext_password}")
else
  mysql_cmd=(mysql "-u${mysql_user}")
  mysqladmin_cmd=(mysqladmin "-u${mysql_user}")
fi
