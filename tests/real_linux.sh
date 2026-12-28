#!/usr/bin/env bash
# shellcheck disable=SC1091,SC2016,SC2329  # the helpers and the quoted commands run through check and until_true
# The whole round with the real Claude Desktop on Linux: three accounts open at once, one of them separate, then quit.
# It never signs in. For a machine you can throw away (CI runs it): it makes accounts in your home folder.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; TOOL="$ROOT/claude-multi-desktop"; out="${1:-real-out}"; mkdir -p "$out" ~/.config
[ -n "${CI:-}" ] || { echo "set CI=1 to run this; it makes and deletes accounts in $HOME"; exit 1; }
export DISPLAY=:7
Xvfb :7 -screen 0 1600x1000x24 >/dev/null 2>&1 &
sleep 1; openbox >/dev/null 2>&1 &
eval "$(dbus-launch --sh-syntax)"
fail=0
check() { local name="$1"; shift; if "$@" >"$out/last" 2>&1; then echo "  ok    $name"; else echo "  FAIL  $name"; tail -5 "$out/last" | sed 's/^/        /'; fail=1; fi; }
until_true() { local _; for _ in $(seq 60); do if "$@" >/dev/null 2>&1; then return 0; fi; sleep 0.5; done; "$@"; }
state() { local l; l="$("$TOOL" list)"; grep -q "^Claude $1  *$2 " <<< "$l"; }
window() { local w; for w in $(xdotool search --onlyvisible --class . 2>/dev/null); do if xprop -id "$w" _NET_WM_PID 2>/dev/null | grep -q "= $1\$"; then return 0; fi; done; return 1; }
pid() { "$TOOL" status --tsv | awk -F'\t' -v n="$1" '$2 == n { print $6 }'; }
code_is() { local c; c="$(sudo python3 "$ROOT/tests/claude_env.py" "$(pid "$1")")"; echo "found: $c"; grep -qxF "$2" <<< "$c"; }

echo "Claude Desktop $(dpkg-query -W -f '${Version}' claude-desktop) on $(. /etc/os-release; echo "$PRETTY_NAME") $(uname -m)"
check "add Main, Work and Client A" bash -c '"$1" add Main --default && "$1" add Work && "$1" add "Client A" --color 2E9D6A' _ "$TOOL"
check "make Client A separate" "$TOOL" separate "Client A"
check "the menu entries are valid" desktop-file-validate ~/.local/share/applications/claude-multi-desktop.*.desktop
check "start Work from its menu entry" gio launch ~/.local/share/applications/claude-multi-desktop.Work.desktop
check "start Client A from its menu entry" gio launch ~/.local/share/applications/claude-multi-desktop.Client.A.desktop
check "open Main" "$TOOL" open Main
for n in Work "Client A" Main; do check "$n is open" until_true state "$n" open; check "$n has a window" until_true window "$(pid "$n")"; done
drawn() { import -window root "$out/three.png"; [ "$(identify -format %k "$out/three.png")" -gt 200 ]; }   # more than a blank window
check "Claude shows its first page" until_true drawn
"$TOOL" status | tee "$out/status.txt"
check "Client A has its own Claude Code folder" code_is "Client A" "$HOME/.claude-client-a"
check "Work has the shared one" code_is Work none
check "quit Work" "$TOOL" quit Work
check "Work is closed" state Work -
check "Client A is still open" state "Client A" open
check "open Work again" "$TOOL" open Work
check "it is open" until_true state Work open
check "quit --all" "$TOOL" quit --all
check "nothing of Claude is left running" bash -c '! pgrep -f "^/usr/lib/claude-desktop/claude-desktop"'
check "doctor" "$TOOL" doctor
for i in ~/.local/share/claude-multi-desktop/icons/*.svg; do rsvg-convert -w 256 "$i" -o "$out/$(basename "$i" .svg).png"; done
check "remove with its data" bash -c '"$1" remove Work --delete-data --yes && [ ! -e ~/.config/Claude-Work ]' _ "$TOOL"
rm -f "$out/last"; exit "$fail"
