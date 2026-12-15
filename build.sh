#!/bin/bash
# Bakes content.js into the HTML so search engines and AI bots see the text without JavaScript.
# Run after every change to content.js or the pages: bash build.sh
set -e
cd "$(dirname "$0")"
EDGE="/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
sed -i "s/content\.js?v=[0-9]*/content.js?v=$(date +%Y%m%d%H%M)/" index.html jacuzzi.html
for f in index jacuzzi; do
  out="$(mktemp)"
  "$EDGE" --headless --disable-gpu --no-first-run --user-data-dir="$(cygpath -w "$(mktemp -d)")" --virtual-time-budget=5000 --dump-dom "file:///$(cygpath -m "$PWD")/$f.html" 2>/dev/null | tr -d '\r' | perl -0pe 's/\s+<\/body>/\n<\/body>/' > "$out"
  grep -q '</html>' "$out" && grep -q "ג'קוזי" "$out" && [ "$(wc -c < "$out")" -gt 5000 ] || { echo "build failed: $f"; exit 1; }
  cp "$out" "$f.html"; echo "$f.html $(wc -c < "$f.html")"
done
