#!/bin/sh
# Reboots every device in FRITZ_IPS via TR-064 (FritzBox and FritzRepeater, FritzOS 6.x - 8.x).
# Output goes to stdout; the caller decides where that ends up (docker logs).

location="/upnp/control/deviceconfig"
uri="urn:dslforum-org:service:DeviceConfig:1"
action="Reboot"
body="<?xml version='1.0' encoding='utf-8'?><s:Envelope s:encodingStyle='http://schemas.xmlsoap.org/soap/encoding/' xmlns:s='http://schemas.xmlsoap.org/soap/envelope/'><s:Body><u:$action xmlns:u='$uri'></u:$action></s:Body></s:Envelope>"

echo "Starting reboot script"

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
  if [ "$code" = "200" ]; then
    echo "Reboot triggered for $ip"
  else
    echo "Reboot FAILED for $ip (HTTP status: $code). Check IP, credentials and that TR-064 is enabled. NOTE: FRITZ!Repeaters may not support custom users, see https://www.home-assistant.io/integrations/fritz/#fritzrepeater"
  fi
done
