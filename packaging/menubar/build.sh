#!/usr/bin/env bash
# Build "Claude Multi Desktop Bar.app", the menu bar item, into OUT (default dist/): a universal binary (Apple silicon
# and Intel, macOS 12 or later) with the claude-multi-desktop script and the usage helper inside, signed ad hoc. Needs
# swiftc (Xcode or the Command Line Tools). Usage: packaging/menubar/build.sh [OUT]
#
# The usage helper is copied from usage-helper/usage-helper, not compiled here: macOS remembers that you allowed it to
# read Claude's keychain key by a hash of its code, so every release must carry the very same helper
# (usage-helper/build.sh explains).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
VERSION="$(sed -n 's/^VERSION="\(.*\)"$/\1/p' claude-multi-desktop)"
OUT="$(mkdir -p "${1:-dist}" && cd "${1:-dist}" && pwd)"
ID=io.github.jackson-cmd.claude-multi-desktop.bar
NAME="Claude Multi Desktop Bar"
EXE=ClaudeMultiDesktopBar
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT

APP="$OUT/$NAME.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$APP/Contents/Helpers"
for arch in arm64 x86_64; do
  swiftc -O -swift-version 5 -target "$arch-apple-macos12" packaging/menubar/main.swift packaging/menubar/live.swift packaging/menubar/settings.swift packaging/menubar/limits.swift packaging/menubar/updater.swift packaging/menubar/hotkey.swift packaging/menubar/signin.swift packaging/menubar/strings.swift -o "$W/$EXE-$arch"
done
lipo -create -output "$APP/Contents/MacOS/$EXE" "$W/$EXE-arm64" "$W/$EXE-x86_64"
install -m 755 claude-multi-desktop "$APP/Contents/Resources/claude-multi-desktop"
cp -p packaging/menubar/usage-helper/usage-helper "$APP/Contents/Helpers/Claude Multi Desktop Bar Usage"
codesign --verify --strict "$APP/Contents/Helpers/Claude Multi Desktop Bar Usage"

osascript -l JavaScript packaging/draw-icon.js "$W/icon.png" "≡" >/dev/null
mkdir -p "$W/icon.iconset"
for sz in 16 32 128 256 512; do
  sips -z "$sz" "$sz" "$W/icon.png" --out "$W/icon.iconset/icon_${sz}x${sz}.png" >/dev/null
  sips -z $((sz * 2)) $((sz * 2)) "$W/icon.png" --out "$W/icon.iconset/icon_${sz}x${sz}@2x.png" >/dev/null
done
iconutil -c icns "$W/icon.iconset" -o "$APP/Contents/Resources/icon.icns"

cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>$NAME</string>
  <key>CFBundleDisplayName</key><string>$NAME</string>
  <key>CFBundleIdentifier</key><string>$ID</string>
  <key>CFBundleExecutable</key><string>$EXE</string>
  <key>CFBundleIconFile</key><string>icon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>12.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHumanReadableCopyright</key><string>MIT License. Unofficial; not affiliated with Anthropic.</string>
</dict>
</plist>
EOF
# The app's text in other languages: one table per language, which macOS picks by the languages in System Settings.
python3 packaging/menubar/strings.py lproj "$APP/Contents/Resources"
codesign --force --sign - "$APP" 2>/dev/null
codesign --verify --deep --strict "$APP"
echo "$APP"
