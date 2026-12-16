#!/bin/bash
# 사용법: bash render.sh <작업폴더>/.work/page.html <작업폴더>/1.png
# page.html을 980 x 1220 PNG로 찍는다. base.css와 글꼴은 page.html 옆으로 자동 복사한다.
set -e
HTML="$1"; OUT="${2:-1.png}"
if [ -z "$HTML" ] || [ ! -f "$HTML" ]; then echo "page.html 경로를 주세요"; exit 1; fi
HERE="$(cd "$(dirname "$0")" && pwd)"
DIR="$(cd "$(dirname "$HTML")" && pwd)"
mkdir -p "$DIR/fonts"
cp "$HERE/../assets/base.css" "$DIR/base.css"
cp -n "$HERE/../assets/fonts/"*.woff2 "$DIR/fonts/" 2>/dev/null || true
case "$OUT" in /*) ABS_OUT="$OUT";; *) ABS_OUT="$(pwd)/$OUT";; esac
BROWSER=""
for c in \
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  "/Applications/Chromium.app/Contents/MacOS/Chromium" \
  "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" \
  "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser" \
  "$(command -v google-chrome 2>/dev/null)" "$(command -v chromium 2>/dev/null)" "$(command -v chromium-browser 2>/dev/null)" \
  "/c/Program Files/Google/Chrome/Application/chrome.exe" "/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"; do
  if [ -n "$c" ] && [ -x "$c" ]; then BROWSER="$c"; break; fi
done
if [ -z "$BROWSER" ]; then echo "NO_BROWSER"; exit 2; fi
PROFILE="$(mktemp -d)"
"$BROWSER" --headless=new --disable-gpu --hide-scrollbars --no-first-run --no-default-browser-check \
  --user-data-dir="$PROFILE" --allow-file-access-from-files \
  --force-device-scale-factor=1 --window-size=980,1220 --virtual-time-budget=6000 \
  --screenshot="$ABS_OUT" "file://$DIR/$(basename "$HTML")" >/dev/null 2>&1
rm -rf "$PROFILE"
if [ ! -s "$ABS_OUT" ]; then echo "RENDER_FAILED"; exit 3; fi
echo "OK"
