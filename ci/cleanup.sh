#!/usr/bin/env bash
source "$(dirname "$0")/common.sh" "$1"
LABEL="$2"
set +e
for K in app db; do
  if docker inspect "$ID-$K" >/dev/null 2>&1; then
    docker logs "$ID-$K" > "reports/container-$K-$LABEL.log" 2>&1
    docker rm -f "$ID-$K"
  fi
done
docker network rm "$NET" >/dev/null 2>&1
exit 0