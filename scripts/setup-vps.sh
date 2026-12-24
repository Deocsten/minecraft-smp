#!/usr/bin/env bash
# One-time preparation of a fresh Ubuntu/Debian VPS: installs Docker and opens the game ports.
# Run as root:   curl -fsSL https://raw.githubusercontent.com/<you>/minecraft-smp/main/scripts/setup-vps.sh | sudo bash
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Please run as root (sudo)." >&2
  exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
  curl -fsSL https://get.docker.com | sh
fi
systemctl enable --now docker

mkdir -p /opt/minecraft-smp

# Firewall on this machine (cloud providers often have a SECOND firewall in their web panel - open the ports there too)
if command -v ufw >/dev/null 2>&1 && ufw status | grep -q "Status: active"; then
  ufw allow 25565/tcp
  ufw allow 19132/udp
fi

echo
echo "Docker is ready. Game folder: /opt/minecraft-smp"
echo "Open in your provider's firewall: 25565/TCP (Java) and 19132/UDP (Bedrock)."
echo "Next: put your .env there (or let the GitHub Action write it) and deploy - see README."
