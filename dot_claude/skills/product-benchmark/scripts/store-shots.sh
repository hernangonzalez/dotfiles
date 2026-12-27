#!/bin/bash
# Download the public App Store record and screenshots for each app.
# usage: bash store-shots.sh <out-dir> <name>:<app-store-id> [...]
set -u
out=${1:?out-dir}; shift
for pair in "$@"; do
  name=${pair%%:*}; id=${pair##*:}; dir="$out/$name"; mkdir -p "$dir"
  curl -sf -m 20 "https://itunes.apple.com/lookup?id=$id&country=us&entity=software" -o "$dir/lookup.json" \
    || { echo "$name: lookup failed"; continue; }
  i=0
  while read -r url; do
    i=$((i + 1)); curl -sf -m 20 "$url" -o "$dir/$(printf %02d "$i").${url##*.}" &
  done < <(jq -r '.results[0] | ((.screenshotUrls // []) + (.ipadScreenshotUrls // []))[]' "$dir/lookup.json" 2>/dev/null)
  wait
  echo "$name: $(find "$dir" -type f ! -name lookup.json | wc -l | tr -d ' ') images"
done
