#!/usr/bin/env bash
# Sealed episode prep, run inside ./p. Ticket: {repo, ref, task: review|prep, ep, pub}. Prints counts only.
set -euo pipefail
t="$RUNNER_TEMP/t/ticket.json"; task=$(jq -r .task "$t"); ep=$(jq -r .ep "$t"); pub=$(jq -r '.pub // empty' "$t")
raw="$RUNNER_TEMP/raw"; narr="$RUNNER_TEMP/narr"; out="$RUNNER_TEMP/out"; mkdir -p "$raw" "$narr" "$out"
python3 - "episodes/$ep/assets.json" "$task" > "$RUNNER_TEMP/list.tsv" <<'PY'
import json,sys
for x in json.load(open(sys.argv[1])):
    if sys.argv[2]=='review' and x.get('kind')!='video': continue
    print(x['name']+'\t'+(('yt:'+x['yt']) if x.get('yt') else x['download']))
PY
ok=0; bad=0
while IFS=$'\t' read -r n u; do
  if [[ "$u" == yt:* ]]; then
    if [ "$task" = review ]; then fmt='bv*[height<=480][ext=mp4]/bv*[height<=480]'; else fmt='bv*[height<=1080][ext=mp4]/bv*[height<=1080]'; fi
    if yt-dlp -q --no-warnings --no-progress --no-playlist -f "$fmt" --remux-video mp4 -o "$raw/$n" -- "${u#yt:}" >/dev/null 2>"$RUNNER_TEMP/yt.err"; then ok=$((ok+1)); else bad=$((bad+1)); echo "$n $(head -c 300 "$RUNNER_TEMP/yt.err" | tr '\n' ' ')" >> "$out/failed.txt"; fi
    continue
  fi
  if curl -sSfL --retry 4 --retry-delay 10 --connect-timeout 20 --max-time 1800 -A "WhenTheEarthStruckBot/1.0 (https://www.youtube.com/@whentheearthstruck) curl" -o "$raw/$n" "$u" 2>/dev/null; then ok=$((ok+1)); else bad=$((bad+1)); echo "$n" >> "$out/failed.txt"; fi
done < "$RUNNER_TEMP/list.tsv"
echo "downloaded $ok, failed $bad"
if [ "$task" = review ]; then
  python3 "$GITHUB_WORKSPACE/tools/review_sheets.py" "$raw" "$out"
  exit 0
fi
cp episodes/$ep/narration/* "$narr/"
( cd "$narr"
  for p1 in *.part1; do [ -e "$p1" ] || continue; b="${p1%.part1}"; ls "$b".part* | sort -V | xargs cat > "$b"; rm -f "$b".part*; done
  sha256sum -c --quiet SHA256SUMS )
for m in episodes/$ep/music/*.mp3 public/ep01/audio/*.mp3; do [ -f "$m" ] && [ ! -f "$raw/$(basename "$m")" ] && cp "$m" "$raw/"; done; true
python3 tools/prep_media.py "$raw" "$narr" "public/$pub" "episodes/$ep/cuts.json" > "$out/prep.log" 2>&1 || { echo "prep_media failed"; tail -c 3000 "$out/prep.log" > "$out/error.txt"; exit 0; }
python3 tools/build_timeline.py "episodes/$ep/edl.json" "public/$pub" "src/doc/$pub-timeline.json" >> "$out/prep.log" 2>&1 || { echo "timeline failed"; exit 0; }
cp "public/$pub/media.json" "src/doc/$pub-timeline.json" "$out/"
mkdir -p "$RUNNER_TEMP/cuts"; for c in public/$pub/vid/c_*.mp4; do [ -f "$c" ] && ln -s "$PWD/$c" "$RUNNER_TEMP/cuts/"; done; true
python3 "$GITHUB_WORKSPACE/tools/review_sheets.py" "$RUNNER_TEMP/cuts" "$out/cutproof" 3 > /dev/null
tar -cf "$RUNNER_TEMP/prep.tar" "public/$pub" "src/doc/$pub-timeline.json"
mkdir -p "$GITHUB_WORKSPACE/prep"
openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -pass env:CHUNK_KEY -in "$RUNNER_TEMP/prep.tar" -out "$GITHUB_WORKSPACE/prep/prep.bin"
echo "prepared bytes $(stat -c %s "$RUNNER_TEMP/prep.tar")"; rm -f "$RUNNER_TEMP/prep.tar"
