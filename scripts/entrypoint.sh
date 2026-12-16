#!/bin/sh
# Installs the crontab and then replaces itself with busybox crond (PID 1, foreground).
# No extra processes, no log files: everything goes to stdout/stderr (docker logs).

mkdir -p /etc/crontabs
: > /etc/crontabs/root

set -f
IFS='|'
for line in $CRONS_LINES; do
  [ -n "$line" ] && echo "$line /scripts/fritzbox-reboot.sh > /proc/1/fd/1 2>&1" >> /etc/crontabs/root
done
unset IFS
set +f

echo "Schedule:"
cat /etc/crontabs/root

# Verify credentials for all devices at startup (never reboots anything). Failures don't stop the container.
/scripts/fritzbox-check.sh 2>&1

case "$RUN_ON_START" in
  true|TRUE|True|1|yes|YES) /scripts/fritzbox-reboot.sh 2>&1 ;;
esac

exec crond -f -l 8 -L /dev/stdout
