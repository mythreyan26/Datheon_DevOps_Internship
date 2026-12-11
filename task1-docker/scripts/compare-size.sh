#!/usr/bin/env bash
# Builds the "naive" image and the optimized image, then prints the size saving.
set -euo pipefail
cd "$(dirname "$0")/.."

docker build -q -f docs/Dockerfile.naive -t datheon-api:naive app >/dev/null
docker build -q -t datheon-api:optimized --target runner app >/dev/null

naive=$(docker image inspect datheon-api:naive --format '{{.Size}}')
optimized=$(docker image inspect datheon-api:optimized --format '{{.Size}}')

echo "Naive image     : $((naive / 1024 / 1024)) MB"
echo "Optimized image : $((optimized / 1024 / 1024)) MB"
echo "Saved           : $(( (naive - optimized) * 100 / naive )) %"
