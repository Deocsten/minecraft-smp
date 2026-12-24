#!/usr/bin/env bash
# CI helper: prints the end of a log file as a GitHub annotation, so the error shows on the run page
# (and through the API) without having to download the whole job log.
# Usage: scripts/annotate-log.sh <file> [title] [lines]
set -uo pipefail
file="${1:?usage: annotate-log.sh <file> [title] [lines]}"
title="${2:-Log}"
lines="${3:-80}"

if [ ! -f "$file" ]; then
  echo "::error title=${title}::no log file: ${file}"
  exit 0
fi

# inside a workflow command, %, CR and LF must be escaped
body=$(tail -n "$lines" "$file" | tr -d '\r' | cut -c1-250 | sed 's/%/%25/g' | awk '{printf "%s%%0A", $0}')
echo "::error title=${title}::${body}"
