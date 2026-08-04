#!/usr/bin/env bash
# Build ConnectOS.app + DMG on THIS Mac, copy to Desktop, open.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="ConnectOS"
VERSION="${CONNECTOS_VERSION:-0.1.0}"
STAGE="$ROOT/dist/stage"
APP="$STAGE/${APP_NAME}.app"
DMG_PATH="$ROOT/dist/${APP_NAME}_${VERSION}_local.dmg"
DESKTOP_DMG="$HOME/Desktop/${APP_NAME}_${VERSION}_local.dmg"

info() { echo "==> $*"; }
die() { echo "ERROR: $*" >&2; exit 1; }

command -v hdiutil >/dev/null || die "hdiutil missing"
command -v codesign >/dev/null || die "codesign missing"

info "Staging .app bundle"
rm -rf "$ROOT/dist"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/app"

# Launcher: serve local UI and open default browser (works offline for assets; fonts optional)
cat > "$APP/Contents/MacOS/ConnectOS" <<'LAUNCH'
#!/bin/bash
set -euo pipefail
RES="$(cd "$(dirname "$0")/../Resources" && pwd)"
PORT=8765
# Free port if a previous ConnectOS helper is lingering
if lsof -nP -iTCP:$PORT -sTCP:Listen >/dev/null 2>&1; then
  PORT=8766
fi
cd "$RES/app"
python3 -m http.server "$PORT" >/tmp/connectos-http.log 2>&1 &
PID=$!
sleep 0.4
open "http://127.0.0.1:${PORT}/"
echo "ConnectOS guide at http://127.0.0.1:${PORT}/ (pid $PID)"
# Keep helper alive briefly so the page can load; leave server running for the session
wait $PID
LAUNCH
chmod +x "$APP/Contents/MacOS/ConnectOS"

cp -R "$ROOT/app/"* "$APP/Contents/Resources/app/"

# Also refresh standalone HTML export at project root
mkdir -p "$ROOT/html"
cp -R "$ROOT/app/"* "$ROOT/html/"
# Rewrite title slightly for file:// browsing
perl -pi -e 's/<title>ConnectOS/<title>ConnectOS (HTML)/' "$ROOT/html/index.html" 2>/dev/null || true

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>ConnectOS</string>
  <key>CFBundleDisplayName</key><string>ConnectOS</string>
  <key>CFBundleIdentifier</key><string>com.darkhearts.connectos</string>
  <key>CFBundleVersion</key><string>${VERSION}</string>
  <key>CFBundleShortVersionString</key><string>${VERSION}</string>
  <key>CFBundleExecutable</key><string>ConnectOS</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

info "Ad-hoc codesign .app"
codesign --force --deep -s - "$APP" 2>/dev/null || codesign --force -s - "$APP"

info "Building DMG"
rm -f "$DMG_PATH"
TMP_DMG="$ROOT/dist/pack"
rm -rf "$TMP_DMG"
mkdir -p "$TMP_DMG"
cp -R "$APP" "$TMP_DMG/"
ln -sf /Applications "$TMP_DMG/Applications"

hdiutil create \
  -volname "ConnectOS" \
  -srcfolder "$TMP_DMG" \
  -ov -format UDZO \
  "$DMG_PATH"

info "Copy to Desktop + open"
cp -f "$DMG_PATH" "$DESKTOP_DMG"
open "$DESKTOP_DMG"
open "$ROOT/html/index.html" 2>/dev/null || true

info "Done"
echo "  App:  $APP"
echo "  DMG:  $DESKTOP_DMG"
echo "  HTML: $ROOT/html/index.html"
