#!/usr/bin/env bash
# Build the macOS installer (.pkg) and disk image (.dmg) of a release into OUT (default dist/).
# Both carry "Claude Multi Desktop Bar.app", the menu bar app with the script inside (packaging/menubar, needs
# swiftc); the .pkg also installs the command to /usr/local/bin and starts the app. They are not signed with an
# Apple Developer ID (the app is signed ad hoc), so Gatekeeper asks the user to allow them once.
# Usage: packaging/build.sh [OUT]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
VERSION="$(sed -n 's/^VERSION="\(.*\)"$/\1/p' claude-multi-desktop)"
OUT="$(mkdir -p "${1:-dist}" && cd "${1:-dist}" && pwd)"
ID=io.github.jackson-cmd.claude-multi-desktop
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT

# 1. The app
mkdir -p "$W/stage"
BAR="$(packaging/menubar/build.sh "$W/stage" | tail -1)"

# 2. The installer: the command in /usr/local/bin, the app in /Applications; afterwards it starts the app
mkdir -p "$W/root/usr/local/bin" "$W/root/Applications"
install -m 755 claude-multi-desktop "$W/root/usr/local/bin/claude-multi-desktop"
ditto "$BAR" "$W/root/Applications/$(basename "$BAR")"
pkgbuild --analyze --root "$W/root" "$W/components.plist" >/dev/null
plutil -replace 0.BundleIsRelocatable -bool NO "$W/components.plist"
pkgbuild --quiet --root "$W/root" --component-plist "$W/components.plist" --identifier "$ID" --version "$VERSION" \
  --scripts packaging/pkg/scripts --install-location / "$W/component.pkg"
mkdir -p "$W/res"
cp packaging/pkg/welcome.html packaging/pkg/conclusion.html "$W/res/"
# The same two pages in other languages (the installer picks by the languages in System Settings), and the note for
# the disk image in every language.
python3 packaging/menubar/strings.py docs "$W/docs"
cp -R "$W"/docs/*.lproj "$W/res/"
cp LICENSE "$W/res/LICENSE.txt"
cat > "$W/distribution.xml" <<XML
<?xml version="1.0" encoding="utf-8"?>
<installer-gui-script minSpecVersion="2">
  <title>claude-multi-desktop $VERSION</title>
  <welcome file="welcome.html" mime-type="text/html"/>
  <license file="LICENSE.txt"/>
  <conclusion file="conclusion.html" mime-type="text/html"/>
  <options customize="never" require-scripts="false" hostArchitectures="arm64,x86_64"/>
  <domains enable_localSystem="true"/>
  <volume-check><allowed-os-versions><os-version min="12.0"/></allowed-os-versions></volume-check>
  <choices-outline><line choice="default"><line choice="$ID"/></line></choices-outline>
  <choice id="default"/>
  <choice id="$ID" visible="false"><pkg-ref id="$ID"/></choice>
  <pkg-ref id="$ID" version="$VERSION" onConclusion="none">component.pkg</pkg-ref>
</installer-gui-script>
XML
productbuild --quiet --distribution "$W/distribution.xml" --resources "$W/res" --package-path "$W" \
  "$OUT/claude-multi-desktop-$VERSION.pkg"

# 3. The disk image: drag the app to Applications, then open it
ln -s /Applications "$W/stage/Applications"
cp "$W/docs/If macOS blocks the app.txt" "$W/stage/"
xattr -w com.apple.TextEncoding "utf-8;134217984" "$W/stage/If macOS blocks the app.txt"   # so TextEdit reads it as UTF-8
hdiutil create -quiet -volname "claude-multi-desktop $VERSION" -srcfolder "$W/stage" -fs HFS+ -format UDZO -ov \
  "$OUT/claude-multi-desktop-$VERSION.dmg"

ls -l "$OUT"/claude-multi-desktop-"$VERSION".{pkg,dmg}
