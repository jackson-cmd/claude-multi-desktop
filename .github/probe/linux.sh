#!/usr/bin/env bash
# What Claude Desktop does on Linux with one data folder per account. Prints facts; it never signs in.
set -uo pipefail
out="${1:-probe-out}"; mkdir -p "$out" ~/.config
export DISPLAY=:7
Xvfb :7 -screen 0 1600x1000x24 >/dev/null 2>&1 &
sleep 1; openbox >/dev/null 2>&1 &
eval "$(dbus-launch --sh-syntax)"
mains() { ps -axo pid=,args= | grep '/claude-desktop' | grep -vE -- '--type=|grep|crashpad|probe' || true; }
claude-desktop > "$out/main.log" 2>&1 &
claude-desktop --user-data-dir="$HOME/.config/Claude-Work" --class=claude-work > "$out/work.log" 2>&1 &
CLAUDE_CONFIG_DIR="$HOME/.claude-personal" claude-desktop --user-data-dir="$HOME/.config/Claude-Personal" > "$out/personal.log" 2>&1 &
sleep 25
dpkg-query -W claude-desktop
echo "== main processes"; mains
echo "== CLAUDE_CONFIG_DIR"; mains | while read -r p _; do echo "$p [$(tr '\0' '\n' < "/proc/$p/environ" | grep ^CLAUDE_CONFIG_DIR)]"; done
echo "== the variable in each main process's children"; mains | while read -r p _; do for c in $(pgrep -P "$p"); do echo "$p -> $c $(ps -o comm= -p "$c") [$(tr '\0' '\n' < "/proc/$c/environ" 2>/dev/null | grep ^CLAUDE_CONFIG_DIR)]"; done; done
echo "== start of each main process's environ"; mains | while read -r p _; do echo "$p $(head -c 120 "/proc/$p/environ" | tr '\0' ' ')"; done
echo "== tools a desktop has"; for t in python3 gio update-desktop-database gtk-update-icon-cache notify-send cpio xdg-open; do printf '%s ' "$t=$(command -v $t || echo none)"; done; echo
echo "== folders"; ls -d ~/.config/Claude* ~/.claude* 2>&1; ls ~/.config/Claude-Work
echo "== windows"; for w in $(xdotool search --onlyvisible --class . 2>/dev/null); do xprop -id "$w" WM_CLASS _NET_WM_PID WM_NAME 2>/dev/null | tr '\n' ' '; echo; done
import -window root "$out/three.png"
echo "== the same account again"; n=$(mains | wc -l); timeout 15 claude-desktop --user-data-dir="$HOME/.config/Claude-Work" >/dev/null 2>&1; echo "exit $?, main processes before $n after $(mains | wc -l)"
echo "== SIGTERM to Work"; p=$(mains | grep Claude-Work | awk '{print $1; exit}'); kill -TERM "$p"
for i in $(seq 1 100); do kill -0 "$p" 2>/dev/null || break; sleep 0.1; done; echo "ended after about $((i / 10)) s; still there: $(kill -0 "$p" 2>/dev/null && echo yes || echo no)"
echo "== left"; mains
