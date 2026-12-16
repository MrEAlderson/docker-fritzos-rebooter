FROM alpine:latest

ENV CRONS_LINES="30 6 * * *|15 18 * * *" \
    FRITZ_IPS="192.168.178.1" \
    FRITZ_USER="admin" \
    FRITZ_PW="FritzBoxUserPassword" \
    LOGGING="true" \
    RUN_ON_START="false"

# curl for the TR-064 call, tzdata for TZ support. busybox (crond, sh) is already in the base image.
RUN apk upgrade --no-cache && apk add --no-cache curl tzdata

COPY --chmod=755 scripts /scripts

ENTRYPOINT ["/scripts/entrypoint.sh"]
