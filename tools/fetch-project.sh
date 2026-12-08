#!/usr/bin/env bash
# Clones the private project into ./p with the read-only deploy key, then removes the key.
set -euo pipefail
t="$RUNNER_TEMP/t/ticket.json"
install -m 700 -d ~/.ssh
printf '%s\n' "$CONTENT_SSH_KEY" > ~/.ssh/c; chmod 600 ~/.ssh/c
ssh-keyscan -t ed25519 github.com >> ~/.ssh/known_hosts 2>/dev/null
repo=$(jq -r .repo "$t"); ref=$(jq -r '.ref // "main"' "$t")
GIT_SSH_COMMAND="ssh -i ~/.ssh/c -o IdentitiesOnly=yes" git clone -q --depth 1 --branch "$ref" "git@github.com:$repo.git" p
rm -f ~/.ssh/c; rm -rf p/.git
