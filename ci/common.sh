#!/usr/bin/env bash
set -euo pipefail
ID="$(echo "$1" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9_.-]/-/g')"
NET="$ID-net"; DB_CTN="$ID-db"; APP_CTN="$ID-app"
CURL_IMAGE="curlimages/curl:8.11.1"
mkdir -p reports
log() { echo "[$(date '+%H:%M:%S')] [$ID] $*"; }