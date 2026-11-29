#!/usr/bin/env bash
source "$(dirname "$0")/common.sh" "$1"
IMAGE="$2"
log "Create network and start PostgreSQL"
docker network create "$NET"
docker run -d --name "$DB_CTN" --network "$NET" --network-alias db \
  -e POSTGRES_DB=ecole -e POSTGRES_USER=ecole -e POSTGRES_PASSWORD=ecole postgres:16-alpine
READY=0
for i in $(seq 1 60); do
  if docker exec "$DB_CTN" pg_isready -h 127.0.0.1 -U ecole -d ecole; then READY=1; break; fi
  sleep 1
done
if [ "$READY" -ne 1 ]; then log "Database not ready"; docker logs "$DB_CTN"; exit 1; fi
log "Start the application"
docker run -d --name "$APP_CTN" --network "$NET" --network-alias app \
  -e DATABASE_URL=postgresql://ecole:ecole@db:5432/ecole -e PGSSL=false \
  -e JWT_SECRET="$JWT_SECRET" -e AUTO_RELANCES=false "$IMAGE"
for i in $(seq 1 60); do
  if [ "$(docker inspect -f '{{.State.Status}}' "$APP_CTN")" != "running" ]; then break; fi
  if docker run --rm --network "$NET" "$CURL_IMAGE" -fsS -o /dev/null --max-time 3 http://app:5000/; then
    log "Application ready"; exit 0
  fi
  sleep 3
done
log "Application not ready"; docker logs "$APP_CTN"; exit 1