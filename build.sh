#!/bin/bash
# Build "Markdown for Mail" into a standalone .app bundle — no Xcode required.
set -euo pipefail
cd "$(dirname "$0")"

APP="MD2Mail.app"
RES="Resources"
EXEC="MD2Mail"

echo "==> Fetching preview libraries (one-time, cached in $RES/)"
fetch() {
  if [ ! -s "$RES/$2" ]; then
    echo "    - $2"
    curl -fsSL "$1" -o "$RES/$2"
  fi
}
fetch "https://cdn.jsdelivr.net/npm/marked/marked.min.js" "marked.min.js"
fetch "https://cdn.jsdelivr.net/gh/highlightjs/cdn-release/build/highlight.min.js" "highlight.min.js"
fetch "https://cdn.jsdelivr.net/gh/highlightjs/cdn-release/build/styles/github.min.css" "hljs-light.css"
fetch "https://cdn.jsdelivr.net/gh/highlightjs/cdn-release/build/styles/github-dark.min.css" "hljs-dark.css"

echo "==> Compiling Swift sources"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

swiftc -O -swift-version 5 -parse-as-library \
  Sources/*.swift \
  -framework SwiftUI -framework AppKit -framework WebKit \
  -o "$APP/Contents/MacOS/$EXEC"

echo "==> Assembling bundle"
cp Info.plist "$APP/Contents/Info.plist"
cp "$RES"/*.js "$RES"/*.css "$RES"/preview.html "$APP/Contents/Resources/"

echo "==> Ad-hoc code signing"
codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true

echo "==> Done: $APP"
echo "    Run with:  open \"$APP\"   (or double-click it in Finder)"
