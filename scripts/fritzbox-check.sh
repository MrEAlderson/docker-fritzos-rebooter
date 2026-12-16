#!/bin/sh
# Checks, without rebooting anything, whether TR-064 authentication works for every IP in FRITZ_IPS.
# Uses the harmless DeviceInfo:GetInfo call. Exit code 1 if at least one device failed.

location="/upnp/control/deviceinfo"
uri="urn:dslforum-org:service:DeviceInfo:1"
action="GetInfo"
body="<?xml version='1.0' encoding='utf-8'?><s:Envelope s:encodingStyle='http://schemas.xmlsoap.org/soap/encoding/' xmlns:s='http://schemas.xmlsoap.org/soap/envelope/'><s:Body><u:$action xmlns:u='$uri'></u:$action></s:Body></s:Envelope>"

failed=0

set -f
IFS='|'
for ip in $FRITZ_IPS; do
  [ -n "$ip" ] || continue
  code=$(curl -s -o /dev/null -w '%{http_code}' -m 10 --anyauth -u "$FRITZ_USER:$FRITZ_PW" \
    "http://$ip:49000$location" \
    -H 'Content-Type: text/xml; charset="utf-8"' \
    -H "SoapAction:$uri#$action" \
    -d "$body")
  case "$code" in
    200) echo "Auth check $ip: SUCCESS" ;;
    401) echo "Auth check $ip: FAILED - login rejected (HTTP 401). Check FRITZ_USER/FRITZ_PW and the user's permissions. NOTE: FRITZ!Repeaters may not support custom users, see https://www.home-assistant.io/integrations/fritz/#fritzrepeater"; failed=1 ;;
    000) echo "Auth check $ip: FAILED - device not reachable or timed out. Check the IP and that TR-064 is enabled."; failed=1 ;;
    *)   echo "Auth check $ip: FAILED - unexpected HTTP status $code."; failed=1 ;;
  esac
done

exit $failed
