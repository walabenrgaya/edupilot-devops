#!/usr/bin/env bash
set -euo pipefail
ID="$1"; NODE_VERSION="$2"; IMAGE="$3"; APP_VERSION="${4:-dev}"
mkdir -p reports
COMMIT="$(git rev-parse --short HEAD)"
START=$(date +%s)
echo "[$ID] Building $IMAGE with Node $NODE_VERSION"
docker build --progress=plain \
  --build-arg NODE_VERSION="$NODE_VERSION" \
  --build-arg APP_VERSION="$APP_VERSION" \
  --build-arg GIT_COMMIT="$COMMIT" \
  -t "$IMAGE" . 2>&1 | tee "reports/build-node$NODE_VERSION.log"
SIZE=$(docker image inspect "$IMAGE" --format '{{.Size}}')
{
  echo "image=$IMAGE"
  echo "node=$NODE_VERSION version=$APP_VERSION commit=$COMMIT"
  echo "build_seconds=$(( $(date +%s) - START )) size_mb=$(( SIZE / 1024 / 1024 ))"
} | tee "reports/image-node$NODE_VERSION.txt"