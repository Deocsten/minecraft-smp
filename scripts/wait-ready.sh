#!/usr/bin/env bash
# Waits until the server log shows N times the "Done (" line (N defaults to 1; after one restart use 2).
# Usage: ./scripts/wait-ready.sh [N]
set -euo pipefail
cd "$(dirname "$0")/.."
want="${1:-1}"

for _ in $(seq 1 150); do
  n=$(docker compose logs mc 2>&1 | grep -c 'Done (' || true)
  if [ "$n" -ge "$want" ]; then
    echo "Server is ready."
    exit 0
  fi
  if [ "$(docker inspect -f '{{.State.Running}}' smp 2>/dev/null || echo false)" != "true" ]; then
    echo "ERROR: the server container stopped. Last log lines:" >&2
    docker compose logs --tail 100 mc >&2 || true
    exit 1
  fi
  sleep 10
done
echo "ERROR: the server did not become ready in time. Last log lines:" >&2
docker compose logs --tail 100 mc >&2 || true
exit 1
