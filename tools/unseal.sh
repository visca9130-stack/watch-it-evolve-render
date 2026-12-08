#!/usr/bin/env bash
# Opens the sealed ticket into $RUNNER_TEMP/t/ticket.json and masks its values. Prints nothing.
set -euo pipefail
d="$RUNNER_TEMP/t"; mkdir -p "$d"; chmod 700 "$d"
printf '%s' "$ENGINE_PRIVATE_KEY" > "$d/e.pem"
printf '%s' "${TICKET%%.*}" | base64 -d > "$d/k.enc"
openssl pkeyutl -decrypt -inkey "$d/e.pem" -pkeyopt rsa_padding_mode:oaep -pkeyopt rsa_oaep_md:sha256 -pkeyopt rsa_mgf1_md:sha256 -in "$d/k.enc" -out "$d/k"
printf '%s' "${TICKET#*.}" | base64 -d | openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -pass file:"$d/k" > "$d/ticket.json"
rm -f "$d/e.pem" "$d/k.enc" "$d/k"
for f in repo composition; do
  v=$(jq -r ".$f // empty" "$d/ticket.json")
  if [ -n "$v" ]; then echo "::add-mask::$v"; echo "::add-mask::${v#*/}"; fi
done
