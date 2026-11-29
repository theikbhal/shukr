#!/usr/bin/env bash
# Builds Shukr.app, installs to /Applications, launches it.
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release
BIN="$(swift build -c release --show-bin-path)"

rm -rf build
OUT="build/Shukr.app"
mkdir -p "$OUT/Contents/MacOS" "$OUT/Contents/Resources"
cp "$BIN/Shukr" "$OUT/Contents/MacOS/Shukr"

swift tools/make_icon.swift build/AppIcon.iconset
iconutil -c icns build/AppIcon.iconset -o "$OUT/Contents/Resources/AppIcon.icns"

cat > "$OUT/Contents/Info.plist" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Shukr</string>
  <key>CFBundleDisplayName</key><string>Shukr</string>
  <key>CFBundleIdentifier</key><string>com.shukr.app</string>
  <key>CFBundleExecutable</key><string>Shukr</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.healthcare-fitness</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PL

codesign --force --deep --sign - "$OUT"

rm -rf /Applications/Shukr.app
ditto "$OUT" /Applications/Shukr.app
echo "Installed: /Applications/Shukr.app"
open /Applications/Shukr.app
