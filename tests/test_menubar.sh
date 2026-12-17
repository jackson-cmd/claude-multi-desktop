#!/usr/bin/env bash
# Tests for the menu bar app: build it, then let it print its menu for a throwaway HOME with a fake Claude.app, an open
# account and an update Claude has downloaded. Nothing is shown on screen and Claude is never opened. Needs swiftc.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOOL="$ROOT/claude-multi-desktop"
T="$(mktemp -d)"
trap '[ ! -f "$T/pid" ] || kill "$(cat "$T/pid")" 2>/dev/null || true; rm -rf "$T"' EXIT

pass=0; fail=0
ok()  { pass=$((pass + 1)); printf '  ok    %s\n' "$1"; }
bad() { fail=$((fail + 1)); printf '  FAIL  %s\n' "$1"; }
has() { if grep -qF -- "$2" <<< "$menu"; then ok "$1"; else bad "$1"; fi; }

echo "menu bar app tests"
mkdir -p "$T/bin"
swiftc -O -swift-version 5 "$ROOT"/packaging/menubar/main.swift "$ROOT"/packaging/menubar/live.swift "$ROOT"/packaging/menubar/settings.swift -o "$T/bin/bar" 2> "$T/build.log" || { cat "$T/build.log"; exit 1; }
cp "$TOOL" "$T/bin/claude-multi-desktop"   # the app runs the script found beside it when it is not inside an app

export HOME="$T/home" CMD_APPS_DIR="$T/apps" CLAUDE_APP="$T/Claude.app" CMD_SYSTEM_APPS="$T/none"
SUP="$HOME/Library/Application Support"
mkdir -p "$SUP/Claude-Work" "$SUP/Claude-Old Team" "$CLAUDE_APP/Contents/MacOS"
printf '#!/bin/sh\ntrap "exit 0" TERM\nwhile :; do sleep 0.1; done\n' > "$CLAUDE_APP/Contents/MacOS/Claude"
chmod +x "$CLAUDE_APP/Contents/MacOS/Claude"
write_info() { # APP VERSION
  cat > "$1/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>local.test.claude</string>
  <key>CFBundleExecutable</key><string>Claude</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$2</string>
</dict></plist>
EOF
  codesign --force --sign - "$1" >/dev/null 2>&1
}
write_info "$CLAUDE_APP" 1.0.0
now=$(( $(date +%s) * 1000 )); old=$(( now - 26 * 3600 * 1000 ))
printf '{"version":2,"samples":[{"t":%s,"org":"o","u":{"fh":31,"sd":57}}]}' "$now" > "$SUP/Claude-Work/plan-usage-history.json"
printf '{"version":2,"samples":[{"t":%s,"org":"o","u":{"sd":80}}]}' "$old" > "$SUP/Claude-Old Team/plan-usage-history.json"
# Claude keeps an account's sign-in in its Cookies database; the menu only checks that the cookie is there.
signed_in() { # FOLDER
  sqlite3 "$1/Cookies" "CREATE TABLE meta(key TEXT, value TEXT); INSERT INTO meta VALUES('version','24');
    CREATE TABLE cookies(host_key TEXT, name TEXT, value TEXT, encrypted_value BLOB, last_access_utc INTEGER);
    INSERT INTO cookies VALUES('.claude.ai','sessionKey','',x'763130',1);"
}
signed_in "$SUP/Claude-Work"; signed_in "$SUP/Claude-Old Team"
"$TOOL" add Work >/dev/null
"$TOOL" add Spare >/dev/null   # made but never logged in
( "$CLAUDE_APP/Contents/MacOS/Claude" --user-data-dir="$SUP/Claude-Work" >/dev/null 2>&1 & echo $! > "$T/pid" )
( "$CLAUDE_APP/Contents/MacOS/Claude" --user-data-dir="$SUP/Claude-Old Team" >/dev/null 2>&1 & echo $! >> "$T/pid" )
sleep 0.3

menu="$("$T/bin/bar" --print-menu)"
has "the menu bar shows fresh weekly usage of an open account" "bar: [ W 57%"
has "usage recorded a day ago is dimmed" "{dim:O 80%}"
has "with no update downloaded the menu says so" "Claude 1.0.0 · no update downloaded yet  (disabled)"
has "and offers to ask Claude to check" "Check for Claude Updates  ⌘U"
has "an open account with its usage and a shortcut" "5-hour 31% · week 57% · recorded"
has "an account opened another way is listed too" "Claude Old Team"
has "quit submenu lists the open accounts" "Quit All Accounts"
has "Settings open from the menu" "Settings…  ⌘,"
has "holding option turns an account into Edit" "⌥ Edit Claude Work…"
has "an account that has not logged in says so" "closed · not signed in, click to log in"
has "accounts can be added from the menu" "Add Account…  ⌘N"
has "with no session running the menu says so" "No Claude Code sessions are running  (disabled)"

# Claude Code sessions: two in Work (one shares its name with a session in Old Team), one in Old Team.
mkdir -p "$HOME/.claude/sessions" "$SUP/Claude-Work/claude-code-sessions" "$SUP/Claude-Old Team/claude-code-sessions"
w="$(sed -n 1p "$T/pid")"; o="$(sed -n 2p "$T/pid")"
printf '{"pid":%s,"hostSessionId":"local_w1","status":"busy","name":"blog redesign"}' "$w" > "$HOME/.claude/sessions/$w.json"
printf '{"pid":%s,"hostSessionId":"local_w2","status":"idle","name":"release notes"}' "$$" > "$HOME/.claude/sessions/$$.json"
printf '{"pid":%s,"hostSessionId":"local_o1","status":"idle","name":"release notes"}' "$o" > "$HOME/.claude/sessions/$o.json"
printf '{"sessionId":"w1"}{"sessionId":"w2"}' > "$SUP/Claude-Work/claude-code-sessions/s.json"
printf '{"sessionId":"o1"}' > "$SUP/Claude-Old Team/claude-code-sessions/s.json"
menu="$("$T/bin/bar" --print-menu)"
has "the sessions submenu counts the running sessions" "Claude Code Sessions (3)"
has "sessions are grouped under their account" "    Claude Work  (disabled)"
has "a session shows its name and whether it is busy" "    blog redesign  busy"
has "option-click copies a take-over request" '⌥ Copy “Take over from blog redesign…”'
has "two sessions with one name are pointed out" "release notes  idle · 2 sessions share this name, rename one"
has "the submenu says what a click does" "Click copies a session’s name.  (disabled)"
has "and what an option-click does" "⌥-click copies a take-over request.  (disabled)"

# The Settings window, printed pane by pane.
settings="$("$T/bin/bar" --print-settings)"
hs() { if grep -qF -- "$2" <<< "$settings"; then ok "$1"; else bad "$1"; fi; }
hs "the Settings window is titled after its pane" "window: Accounts"
hs "Settings lists every account with its state" "-- Claude Work  [list: Open · 57% this week]"
hs "an account made here can be renamed" "{Work}"
hs "and given another icon style" "*Letter* | Claude | Picture…"
hs "and removed" "[Remove Account…]"
hs "an account that has not logged in says how to log in" \
  "log in with your email address and the code Claude emails you, not Continue with Google"
hs "an account whose launcher was removed can get one again" "[Make a Launcher…]"
hs "or have its sign-in and chats deleted" "[Delete Account Data…]"
hs "General sets what the menu bar shows" "<Weekly usage>"
hs "and checks the launchers" "[Check and Repair]"
hs "About links to the guide" "[Guide]"

STAGE="$HOME/Library/Caches/local.test.claude.ShipIt/update.Zz9/Claude.app"
mkdir -p "$STAGE/Contents/MacOS"; cp "$CLAUDE_APP/Contents/MacOS/Claude" "$STAGE/Contents/MacOS/"; write_info "$STAGE" 1.10.0
menu="$("$T/bin/bar" --print-menu)"
has "a downloaded update shows as an arrow in the menu bar" " ↑]"
has "a downloaded update is offered first" "Update Claude to 1.10.0 and reopen accounts…  ⌘U"

echo
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
