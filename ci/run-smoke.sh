#!/usr/bin/env bash
source "$(dirname "$0")/common.sh" "$1"
LABEL="$2"
set +e
docker run --rm -i --network "$NET" "$CURL_IMAGE" sh -s -- http://app:5000 "${3:-}" \
  < "$(dirname "$0")/smoke.sh" | tee "reports/smoke-$LABEL.txt"
RC=${PIPESTATUS[0]}
docker logs "$APP_CTN" > "reports/container-app-$LABEL.log" 2>&1
docker logs "$DB_CTN" > "reports/container-db-$LABEL.log" 2>&1
exit "$RC"