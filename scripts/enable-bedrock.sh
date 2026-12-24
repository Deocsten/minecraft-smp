#!/usr/bin/env bash
# Bedrock players (phones, consoles...) join with their Xbox account through Floodgate.
# For that, Geyser's "auth-type" must be "floodgate" (official Floodgate setup step).
# Geyser creates its config only after the FIRST start, so run this once after the first start.
set -euo pipefail
cd "$(dirname "$0")/.."

CFG=/data/plugins/Geyser-Spigot/config.yml
mc() { docker compose exec -T mc "$@"; }

echo "Waiting for Geyser to create its config (the first start downloads Paper and the plugins, a few minutes)..."
for _ in $(seq 1 120); do
  if mc test -f "$CFG" 2>/dev/null; then break; fi
  sleep 5
done
if ! mc test -f "$CFG" 2>/dev/null; then
  echo "ERROR: $CFG was not created. Look at the log:  docker compose logs mc" >&2
  exit 1
fi

if mc grep -Eq '^[[:space:]]*auth-type:[[:space:]]*floodgate' "$CFG"; then
  echo "Geyser already uses floodgate authentication. Nothing to do."
  exit 0
fi

mc sed -i -E 's/^([[:space:]]*auth-type:[[:space:]]*)[A-Za-z]+/\1floodgate/' "$CFG"
mc grep -E '^[[:space:]]*auth-type:' "$CFG"
echo "Restarting the server so the change takes effect..."
docker compose restart mc
echo "Done. Bedrock players can now join with their Xbox account (UDP port 19132)."
