#!/usr/bin/env bash
# Build the Debian package, look inside it, and with --install put it on this machine with apt and run the command
# (sudo; meant for CI runners and throwaway containers). Linux with dpkg only.
# Usage: bash tests/test_deb.sh [--install]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
v="$(sed -n 's/^VERSION="\(.*\)"$/\1/p' "$ROOT/claude-multi-desktop")"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
fail=0
ok()  { printf '  ok    %s\n' "$1"; }
bad() { printf '  FAIL  %s\n' "$1"; fail=1; }

echo "claude-multi-desktop Debian package"
deb="$(python3 "$ROOT/packaging/build_deb.py" "$T")"
if [ "$deb" = "$T/claude-multi-desktop_${v}_all.deb" ] && [ -s "$deb" ]; then ok "builds $(basename "$deb")"; else bad "builds the package"; fi
if [ "$(dpkg-deb -f "$deb" Package Version Architecture Depends | tr '\n' ' ')" = "Package: claude-multi-desktop Version: $v Architecture: all Depends: python3 " ]; then
  ok "names the package, its version and python3"
else bad "control file"; dpkg-deb -f "$deb"; fi
dpkg-deb -x "$deb" "$T/root"
if cmp -s "$T/root/usr/bin/claude-multi-desktop" "$ROOT/claude-multi-desktop" && [ -x "$T/root/usr/bin/claude-multi-desktop" ]; then ok "carries the script, executable"; else bad "the script inside"; fi
if dpkg-deb -c "$deb" | awk '$2 != "root/root" { bad = 1 } END { exit bad }'; then ok "every file belongs to root"; else bad "file owners"; dpkg-deb -c "$deb"; fi

if [ "${1:-}" = --install ]; then
  sudo=sudo; [ "$(id -u)" -ne 0 ] || sudo=""
  if $sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "$deb" >/dev/null; then ok "apt installs it"; else bad "apt install"; fi
  if [ "$(/usr/bin/claude-multi-desktop version)" = "claude-multi-desktop $v" ]; then ok "the installed command runs"; else bad "the installed command"; fi
  if $sudo apt-get remove -y -qq claude-multi-desktop >/dev/null && [ ! -e /usr/bin/claude-multi-desktop ]; then ok "apt removes it"; else bad "apt remove"; fi
fi
[ "$fail" -eq 0 ]
