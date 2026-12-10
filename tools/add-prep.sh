#!/usr/bin/env bash
# If the ticket names a prep run, add its locked prepared media into ./p.
# Never overwrite src/: the committed timeline (src/doc/*-timeline.json) is the edit to render. Prints nothing else.
set -euo pipefail
t="$RUNNER_TEMP/t/ticket.json"; pr=$(jq -r '.prep_run // empty' "$t"); [ -z "$pr" ] && exit 0
gh run download "$pr" -n prep -D "$RUNNER_TEMP/prep" -R "$GITHUB_REPOSITORY"
openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -pass env:CHUNK_KEY -in "$RUNNER_TEMP/prep/prep.bin" | tar -x -C p --exclude='src/*' --exclude='./src/*'
rm -rf "$RUNNER_TEMP/prep"; echo "prepared media added"
