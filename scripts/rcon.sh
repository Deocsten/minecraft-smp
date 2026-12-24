#!/usr/bin/env bash
# Run a console command on the server, e.g.:   ./scripts/rcon.sh op MyName
#                                              ./scripts/rcon.sh list
set -euo pipefail
cd "$(dirname "$0")/.."
exec docker compose exec -T mc rcon-cli "$@"
