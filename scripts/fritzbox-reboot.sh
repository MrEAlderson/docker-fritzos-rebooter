#!/bin/sh
# Reboots every device in FRITZ_IPS via TR-064 (FritzBox and FritzRepeater, FritzOS 6.x - 8.x).
# Output goes to stdout only when LOGGING is enabled; the caller decides where stdout ends up.

location="/upnp/control/deviceconfig"
uri="urn:dslforum-org:service:DeviceConfig:1"
action="Reboot"
body="<?xml version='1.0' encoding='utf-8'?><s:Envelope s:encodingStyle='http://schemas.xmlsoap.org/soap/encoding/' xmlns:s='http://schemas.xmlsoap.org/soap/envelope/'><s:Body><u:$action xmlns:u='$uri'></u:$action></s:Body></s:Envelope>"

case "$LOGGING" in
  true|TRUE|True|1|yes|YES) log=1 ;;
  *) log=0 ;;
esac

[ "$log" = 1 ] && echo "Starting reboot script"

set -f
IFS='|'
for ip in $FRITZ_IPS; do
  [ -n "$ip" ] || continue
  # --anyauth lets curl negotiate digest/basic auth, as required by the device's TR-064 service.
  code=$(curl -s -o /dev/null -w '%{http_code}' -m 10 --anyauth -u "$FRITZ_USER:$FRITZ_PW" \
    "http://$ip:49000$location" \
    -H 'Content-Type: text/xml; charset="utf-8"' \
    -H "SoapAction:$uri#$action" \
    -d "$body")
  if [ "$log" = 1 ]; then
    if [ "$code" = "200" ]; then
      echo "Reboot triggered for $ip"
    else
      echo "Reboot FAILED for $ip (HTTP status: $code). Check IP, credentials and that TR-064 is enabled."
    fi
  fi
done
