#!/bin/sh
# Installs the crontab and then replaces itself with busybox crond (PID 1, foreground).
# No extra processes, no log files: everything goes to stdout/stderr (docker logs).

is_true() {
  case "$1" in
    true|TRUE|True|1|yes|YES) return 0 ;;
    *) return 1 ;;
  esac
}

if is_true "$LOGGING"; then
  out=/proc/1/fd/1
  crond_log=/dev/stdout
else
  out=/dev/null
  crond_log=/dev/null
fi

mkdir -p /etc/crontabs
: > /etc/crontabs/root

set -f
IFS='|'
for line in $CRONS_LINES; do
  [ -n "$line" ] && echo "$line /scripts/fritzbox-reboot.sh > $out 2>&1" >> /etc/crontabs/root
done
unset IFS
set +f

if is_true "$LOGGING"; then
  echo "Schedule:"
  cat /etc/crontabs/root
fi

# Verify credentials for all devices at startup (never reboots anything). Failures don't stop the container.
if is_true "$LOGGING"; then
  /scripts/fritzbox-check.sh 2>&1
else
  /scripts/fritzbox-check.sh > /dev/null 2>&1
fi

if is_true "$RUN_ON_START"; then
  /scripts/fritzbox-reboot.sh > "$( is_true "$LOGGING" && echo /dev/stdout || echo /dev/null )" 2>&1
fi

exec crond -f -l 8 -L "$crond_log"
