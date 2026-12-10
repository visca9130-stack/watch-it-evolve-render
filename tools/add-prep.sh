#!/usr/bin/env bash
# If the ticket names a prep run, add its locked prepared media into ./p.
# A real committed timeline (src/doc/*-timeline.json with narration) is the edit to render and is kept;
# a placeholder timeline (no narration) is replaced by the one prep built. Prints nothing else.
set -euo pipefail
t="$RUNNER_TEMP/t/ticket.json"; pr=$(jq -r '.prep_run // empty' "$t"); [ -z "$pr" ] && exit 0
gh run download "$pr" -n prep -D "$RUNNER_TEMP/prep" -R "$GITHUB_REPOSITORY"
keep="$RUNNER_TEMP/keep"; mkdir -p "$keep"
for f in p/src/doc/*-timeline.json; do
  [ -f "$f" ] || continue
  n=$(jq '(.narration // []) | length' "$f" 2>/dev/null || echo 0)
  [ "$n" -gt 0 ] && cp "$f" "$keep/"
done
openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -pass env:CHUNK_KEY -in "$RUNNER_TEMP/prep/prep.bin" | tar -x -C p
for f in "$keep"/*-timeline.json; do [ -f "$f" ] && cp "$f" p/src/doc/; done
rm -rf "$RUNNER_TEMP/prep" "$keep"; echo "prepared media added"
