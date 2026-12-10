#!/usr/bin/env bash
# Sealed narration, run inside ./p. Ticket: {repo, ref, task: narrate, ep}. Channel voice is fixed: am_michael @ 0.92. Prints totals only.
set -euo pipefail
t="$RUNNER_TEMP/t/ticket.json"; ep=$(jq -r .ep "$t"); o="$RUNNER_TEMP/narr"; mkdir -p "$o"
python tools/tts_kokoro.py "episodes/$ep/script.md" ALL am_michael 0.92 "$o" > "$RUNNER_TEMP/tts.log" 2>&1 || { echo "tts failed"; tail -c 2000 "$RUNNER_TEMP/tts.log" | grep -iE 'error|exception' | head -5 || true; exit 1; }
cd "$o"; for w in [0-9]*.wav; do ffmpeg -loglevel error -y -i "$w" -b:a 192k "${w%.wav}.mp3"; rm -f "$w"; done
sha256sum [0-9]*.mp3 > SHA256SUMS
echo "files $(ls [0-9]*.mp3 | wc -l), minutes $(jq '.total_seconds/60|floor' timings.json)"
