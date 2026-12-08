#!/usr/bin/env bash
# Usage: render-piece.sh <out> [remotion flags...]. Runs inside ./p.
set -euo pipefail
t="$RUNNER_TEMP/t/ticket.json"
out="$1"; shift
c=$(jq -r .composition "$t")
scale=$(jq -r '.scale // empty' "$t")
extra=(); [ -n "$scale" ] && extra+=("--scale=$scale")
npx remotion render src/index.ts "$c" "$out" --log=error "${extra[@]}" "$@" > /dev/null
