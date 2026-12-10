# Lock a directory for the owner only: tar, one-time AES key, key wrapped by video_public.pem. Usage: lock-for-owner.sh DIR OUTDIR
set -euo pipefail
src=$1; L=$2; mkdir -p "$L"
tar -C "$src" -cf "$RUNNER_TEMP/o.tar" .
openssl rand -hex 32 | tr -d '\n' > "$RUNNER_TEMP/k"
openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -pass file:"$RUNNER_TEMP/k" -in "$RUNNER_TEMP/o.tar" -out "$L/video.bin"
openssl pkeyutl -encrypt -pubin -inkey "$GITHUB_WORKSPACE/video_public.pem" -pkeyopt rsa_padding_mode:oaep -pkeyopt rsa_oaep_md:sha256 -pkeyopt rsa_mgf1_md:sha256 -in "$RUNNER_TEMP/k" -out "$L/key.bin"
shred -u "$RUNNER_TEMP/k" "$RUNNER_TEMP/o.tar"
