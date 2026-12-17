#!/usr/bin/env bash
# Rebuild the usage helper (usage-helper next to this script) from main.swift. Only for a change to main.swift.
#
# macOS remembers that you allowed the helper to read "Claude Safe Storage" by a hash of the helper's code. The app's
# build.sh therefore copies the usage-helper kept in the repository instead of compiling it, so that every release
# carries the same helper and nobody is asked again after an update. Each rebuild changes that hash: everyone who
# installs the next release is asked once more. BUILT_FROM records the SHA-256 of the main.swift it was built from,
# and tests/test_menubar.sh fails when the two disagree.
set -euo pipefail
cd "$(dirname "$0")"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
cp main.swift "$W/main.swift"
for arch in arm64 x86_64; do
  (cd "$W" && swiftc -O -swift-version 5 -target "$arch-apple-macos12" -file-prefix-map "$W=." main.swift -o "helper-$arch")
done
lipo -create -output "$W/usage-helper" "$W/helper-arm64" "$W/helper-x86_64"
strip -x "$W/usage-helper" 2>/dev/null || true
codesign --force --sign - --options runtime --identifier io.github.jackson-cmd.claude-multi-desktop.usage "$W/usage-helper"
mv "$W/usage-helper" usage-helper
{ shasum -a 256 main.swift | cut -d' ' -f1; swiftc --version 2>&1 | head -1; } > BUILT_FROM
codesign -dvvv usage-helper 2>&1 | grep -E '^(Identifier|CDHash|CodeDirectory)'
