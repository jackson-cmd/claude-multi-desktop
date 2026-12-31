#!/usr/bin/env bash
# Tests for the menu bar app: build it, then let it print its menu for a throwaway HOME with a fake Claude.app, an open
# account and an update Claude has downloaded. Nothing is shown on screen and Claude is never opened. Needs swiftc.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOOL="$ROOT/claude-multi-desktop"
T="$(mktemp -d)"
PREFS="cmd-bar-test-$$"   # the app's settings go to this throwaway domain, removed at the end
PREFS_FILE="$HOME/Library/Preferences/$PREFS.plist"
trap '[ ! -f "$T/pid" ] || kill -CONT $(cat "$T/pid") 2>/dev/null; [ ! -f "$T/pid" ] || kill $(cat "$T/pid") 2>/dev/null; defaults delete "$PREFS" >/dev/null 2>&1; rm -f "$PREFS_FILE"; rm -rf "$T"' EXIT

pass=0; fail=0
ok()  { pass=$((pass + 1)); printf '  ok    %s\n' "$1"; }
bad() { fail=$((fail + 1)); printf '  FAIL  %s\n' "$1"; }
has() { if grep -qF -- "$2" <<< "$menu"; then ok "$1"; else bad "$1"; fi; }

echo "menu bar app tests"
mkdir -p "$T/bin"
swiftc -O -swift-version 5 "$ROOT"/packaging/menubar/main.swift "$ROOT"/packaging/menubar/live.swift "$ROOT"/packaging/menubar/settings.swift "$ROOT"/packaging/menubar/limits.swift "$ROOT"/packaging/menubar/updater.swift "$ROOT"/packaging/menubar/hotkey.swift "$ROOT"/packaging/menubar/signin.swift "$ROOT"/packaging/menubar/strings.swift -o "$T/bin/bar" 2> "$T/build.log" || { cat "$T/build.log"; exit 1; }
cp "$TOOL" "$T/bin/claude-multi-desktop"   # the app runs the script found beside it when it is not inside an app

export HOME="$T/home" CMD_APPS_DIR="$T/apps" CLAUDE_APP="$T/Claude.app" CMD_SYSTEM_APPS="$T/none" CMD_BAR_PREFS="$PREFS"
SUP="$HOME/Library/Application Support"
mkdir -p "$SUP/Claude-Work" "$SUP/Claude-Old Team" "$CLAUDE_APP/Contents/MacOS"
# A stand-in for Claude that quits when asked, and by itself once its folder is gone or after ten minutes, so that a
# test run that is cut short leaves nothing running.
# shellcheck disable=SC2016  # the stand-in expands these itself
printf '#!/bin/sh\ntrap "exit 0" TERM\nn=0; while [ -e "$0" ] && [ "$n" -lt 6000 ]; do sleep 0.1; n=$((n + 1)); done\n' \
  > "$CLAUDE_APP/Contents/MacOS/Claude"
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

# Other languages. With a table that puts every text in [[ ]], the menu and the Settings window ask for no text that
# the table lacks: the texts strings.py reads out of the code are the ones the app looks up.
python3 "$ROOT/packaging/menubar/strings.py" pseudo "$T/pseudo.strings"
marked_menu="$(CMD_BAR_STRINGS="$T/pseudo.strings" CMD_BAR_STRINGS_MISSED="$T/missed" "$T/bin/bar" --print-menu)"
marked_settings="$(CMD_BAR_STRINGS="$T/pseudo.strings" CMD_BAR_STRINGS_MISSED="$T/missed" "$T/bin/bar" --print-settings)"
[ -z "${CMD_TEST_DUMP:-}" ] || { printf '%s\n' "$marked_menu" > "$CMD_TEST_DUMP/menu.txt"; printf '%s\n' "$marked_settings" > "$CMD_TEST_DUMP/settings.txt"; }
if [ ! -s "$T/missed" ]; then ok "every text the app asks for is in the table of texts"
else bad "every text the app asks for is in the table of texts"; sed 's/^/        missing: /' "$T/missed" | sort -u | head -5; fi
if grep -qF '[[Settings…]]' <<< "$marked_menu"; then ok "the menu takes its text from the table"; else bad "the menu takes its text from the table"; fi
if grep -qF '[[Check for updates automatically]]' <<< "$marked_settings"; then ok "and so does the Settings window"
else bad "and so does the Settings window"; fi
if python3 "$ROOT/packaging/menubar/strings.py" --check >/dev/null; then ok "every translation fits its text"
else bad "every translation fits its text"; python3 "$ROOT/packaging/menubar/strings.py" --check | head -5; fi

# CMD_TEST_RENDER=FOLDER draws the Settings window and prints the menu in every language there, to look for text
# that is cut off or that stayed in English.
if [ -n "${CMD_TEST_RENDER:-}" ]; then
  python3 "$ROOT/packaging/menubar/strings.py" lproj "$T/lproj" >/dev/null
  for d in "$T"/lproj/*.lproj; do
    l="$CMD_TEST_RENDER/$(basename "$d" .lproj)"; mkdir -p "$l"
    CMD_BAR_STRINGS="$d/Localizable.strings" "$T/bin/bar" --render-settings "$l" >/dev/null
    CMD_BAR_STRINGS="$d/Localizable.strings" "$T/bin/bar" --print-menu > "$l/menu.txt"
    CMD_BAR_STRINGS="$d/Localizable.strings" "$T/bin/bar" --print-settings > "$l/settings.txt"
  done
fi

# Claude's menus follow the language Claude runs in, so its Check for Updates item is looked up under the name it
# has in each language. The names come from the installed Claude: here a small app.asar laid out like Claude's.
mkdir -p "$CLAUDE_APP/Contents/Resources"
python3 - "$CLAUDE_APP/Contents/Resources/app.asar" <<'ASAR'
import json, struct, sys
tables = {"en-US.json": {"a1": "Check for Updates…", "b2": "Quit"},
          "de-DE.json": {"a1": "Nach Updates suchen…", "b2": "Beenden"},
          "ja-JP.json": {"a1": "アップデートを確認…"}, "broken.json": None}
body, entries = b"", {}
for name, table in tables.items():
    blob = b"{not json" if table is None else json.dumps(table, ensure_ascii=False).encode()
    entries[name] = {"size": len(blob), "offset": str(len(body))}
    body += blob
index = json.dumps({"files": {"resources": {"files": {"i18n": {"files": entries}}}}}).encode()
pad = -len(index) % 4
open(sys.argv[1], "wb").write(struct.pack("<IIII", 4, len(index) + pad + 8, len(index) + pad + 4, len(index))
                              + index + b"\0" * pad + body)
ASAR
titles="$("$T/bin/bar" --print-claude-menu-titles)"
if [ "$titles" = "$(printf 'Check for Updates\nNach Updates suchen\nアップデートを確認')" ]; then
  ok "Claude's Check for Updates is known under the name each of Claude's languages gives it"
else bad "Claude's menu item in other languages: $titles"; fi
rm "$CLAUDE_APP/Contents/Resources/app.asar"
if [ "$("$T/bin/bar" --print-claude-menu-titles)" = "Check for Updates" ]; then ok "without Claude's language files the English name is used"
else bad "the English name alone when Claude has no language files"; fi

# The Settings window, printed pane by pane.
settings="$("$T/bin/bar" --print-settings)"
hs() { if grep -qF -- "$2" <<< "$settings"; then ok "$1"; else bad "$1"; fi; }
hs "the Settings window is titled after its pane" "window: Accounts"
hs "Settings lists every account with its state" "-- Claude Work  [list: Open · 57% this week]"
hs "an account made here can be renamed" "{Work}"
hs "and given another icon style" "*Letter* | Claude | Picture…"
hs "and removed" "[Remove Account…]"
hs "an account that has not logged in says how to log in" \
  "log in with your email address, not Continue with Google. Claude emails a link: open it on your phone"
hs "an account whose launcher was removed can get one again" "[Make a Launcher…]"
hs "or have its sign-in and chats deleted" "[Delete Account Data…]"
hs "General sets what the menu bar shows" "<Weekly usage>"
hs "and checks the launchers" "[Check and Repair]"
hs "About links to the guide" "[Guide]"
hs "every account can get usage limits, off at first" "[ ] Warn me at"
hs "a hard limit pauses its sessions" "[ ] Hard limit at"
hs "resuming at the reset waits for a hard limit" "[ ] Resume them when usage is below the limit again (disabled)"
hs "General records a shortcut that opens the menu" "[Record Shortcut]"
hs "updates are checked by default" "[x] Check for updates automatically"
hs "but installed by themselves only when asked" "[ ] Download and install updates automatically"
hs "when Claude closes an account to update, every account follows, on at first" "[x] When Claude closes an account to update, update every account"
hs "settings can be reset" "[Restore Defaults…]"
hs "and the app uninstalled" "[Uninstall…]"
hs "About checks for updates" "[Check for Updates…]"
hs "and copies what a bug report needs" "[Copy Diagnostic Info]"
hs "About lists what the app does" "Usage limits per account"

# A separate account: Settings says so, its session is listed as separate, and a name is only a duplicate among sessions
# that can reach each other.
hs "every account made here can get a Claude Code of its own, off at first" "[ ] Keep sessions and setup separate from my other accounts"
"$TOOL" separate Spare --empty >/dev/null
mkdir -p "$HOME/.claude-spare/sessions" "$SUP/Claude-Spare/claude-code-sessions"
printf '{"pid":%s,"hostSessionId":"local_s1","status":"idle","name":"blog redesign"}' "$w" > "$HOME/.claude-spare/sessions/$w.json"
settings="$("$T/bin/bar" --print-settings)"; menu="$("$T/bin/bar" --print-menu)"
hs "Settings shows an account that is separate" "[x] Keep sessions and setup separate from my other accounts"
hs "and where its Claude Code is" ".claude-spare. Sessions in other accounts no longer list or message its sessions."
has "its sessions are listed as separate" "    Claude Spare · separate  (disabled)"
if ! grep -q "blog redesign.*share this name" <<< "$menu"; then ok "a name used on both sides is no duplicate"; else bad "a name used on both sides is no duplicate"; fi
has "while two sessions that see each other still are" "release notes  idle · 2 sessions share this name, rename one"
"$TOOL" share Spare >/dev/null; rm -rf "$HOME/.claude-spare" "$SUP/Claude-Spare/claude-code-sessions"
settings="$("$T/bin/bar" --print-settings)"; menu="$("$T/bin/bar" --print-menu)"

# The order of the accounts, as dragged in Settings: the menu, its ⌘1–⌘9 and the Settings list all follow it.
first_of() { grep -oE "^(-- )?Claude (Work|Spare)" | head -1 | sed 's/^-- //'; }
before="$(first_of <<< "$menu")"
other="Claude Spare"; [ "$before" != "Claude Spare" ] || other="Claude Work"
defaults write "$PREFS" accountOrder -array "$SUP/Claude-${other#Claude }"
menu="$("$T/bin/bar" --print-menu)"; settings="$("$T/bin/bar" --print-settings)"
if [ "$(first_of <<< "$menu")" = "$other" ] && [ "$(first_of <<< "$settings")" = "$other" ]; then
  ok "an account moved to the top comes first in the menu and in Settings"
else bad "an account moved to the top comes first in the menu and in Settings ($before, then $(first_of <<< "$menu"))"; fi
if grep -A1 -F "$other" <<< "$menu" | grep -qF "⌘1"; then ok "and gets ⌘1"; else bad "and gets ⌘1"; fi
defaults delete "$PREFS" accountOrder
menu="$("$T/bin/bar" --print-menu)"

# A menu that is open is changed in place: rebuilding it under the pointer made it jump and grow.
open="$("$T/bin/bar" --check-open-menu)"
op() { if grep -qF -- "$2" <<< "$open"; then ok "$1"; else bad "$1: $open"; fi; }
op "an open menu keeps its items and shows new usage" "open, same shape: same items, new usage shown"
op "a change of shape waits until the menu closes" "open, new shape: same items, rebuilt when closed"
op "and then the menu is rebuilt" "closed: rebuilt"

# Usage limits. Work used 57% of its week; a warning at 50% is shown once.
limits() { # WARN PAUSE
  defaults write "$PREFS" usageLimits "<dict><key>$SUP/Claude-Work</key><dict><key>warn</key><integer>$1</integer><key>pause</key><integer>$2</integer></dict></dict>"
}
lim() { if grep -qF -- "$2" <<< "$out"; then ok "$1"; else bad "$1"; fi; }
limits 50 0
out="$("$T/bin/bar" --check-limits)"
lim "a warning shows at the share set" "alert: Claude Work has used 57% of its weekly limit."
out="$("$T/bin/bar" --check-limits)"
if ! grep -q "^alert:" <<< "$out"; then ok "and only once"; else bad "and only once"; fi
# A hard limit pauses the account's Claude Code sessions, never Claude itself or other processes.
mkdir -p "$T/cc"; printf '#include <unistd.h>\nint main(void){for(;;)pause();}\n' | cc -x c - -o "$T/cc/claude"
( "$T/cc/claude" >/dev/null 2>&1 & echo $! > "$T/cc/pid" ); c="$(cat "$T/cc/pid")"; echo "$c" >> "$T/pid"
printf '{"pid":%s,"hostSessionId":"local_w3","status":"busy","name":"long refactor"}' "$c" > "$HOME/.claude/sessions/$c.json"
printf '{"sessionId":"w1"}{"sessionId":"w2"}{"sessionId":"w3"}' > "$SUP/Claude-Work/claude-code-sessions/s.json"
limits 50 55
out="$("$T/bin/bar" --check-limits)"
lim "a hard limit says what it did" "alert: Claude Work reached 57% of its weekly limit. Its 1 Claude Code session is paused"
lim "the session is stopped" "paused: long refactor in Claude-Work, stopped"
if [ "$(grep -c '^paused:' <<< "$out")" = 1 ]; then ok "only Claude Code sessions are paused"; else bad "only Claude Code sessions are paused"; fi
lim "the menu offers to resume them" "Resume Claude Work’s Paused Sessions (1)"
lim "the menu bar shows a pause sign" "⏸]"
lim "the account says its sessions are paused" "1 session paused"
lim "resuming lets it run again" "after resume: running"

# Updates of the app itself, from a release described as GitHub does, with a disk image on this Mac.
make_bar() { # APP VERSION
  mkdir -p "$1/Contents/MacOS" "$1/Contents/Resources"
  cp "$T/bin/bar" "$1/Contents/MacOS/ClaudeMultiDesktopBar"
  cp "$TOOL" "$1/Contents/Resources/claude-multi-desktop"
  printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' \
    '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">' \
    '<plist version="1.0"><dict>' \
    '<key>CFBundleIdentifier</key><string>io.github.jackson-cmd.claude-multi-desktop.bar</string>' \
    '<key>CFBundleExecutable</key><string>ClaudeMultiDesktopBar</string>' \
    '<key>CFBundlePackageType</key><string>APPL</string>' \
    "<key>CFBundleShortVersionString</key><string>$2</string>" \
    '</dict></plist>' > "$1/Contents/Info.plist"
  codesign --force --sign - "$1" >/dev/null 2>&1
}
make_bar "$T/Bar.app" 0.0.1
mkdir -p "$T/dmgsrc"; make_bar "$T/dmgsrc/Claude Multi Desktop Bar.app" 9.9.9
hdiutil create -quiet -fs HFS+ -srcfolder "$T/dmgsrc" -volname Update -format UDRO "$T/u.dmg"
sum="$(shasum -a 256 "$T/u.dmg" | cut -d' ' -f1)"; size="$(stat -f%z "$T/u.dmg")"
release() { # DIGEST
  printf '{"tag_name":"v9.9.9","draft":false,"prerelease":false,"html_url":"https://example.invalid/r","body":"### New\\n- **Faster** updates\\n\\n### Install\\nbrew install","assets":[{"name":"claude-multi-desktop-9.9.9.dmg","browser_download_url":"file://%s/u.dmg","size":%s,"digest":"sha256:%s"}]}' "$T" "$size" "$1" > "$T/release.json"
}
version_of() { /usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$1/Contents/Info.plist"; }
release 0000
export CMD_BAR_RELEASES_URL="file://$T/release.json"
out="$("$T/Bar.app/Contents/MacOS/ClaudeMultiDesktopBar" --check-update)"
lim "the newest release is found and compared" "current 0.0.1, latest 9.9.9, newer"
lim "its checksum is read" "checksum listed"
lim "its notes stop before the install steps" "notes: ### New | - **Faster** updates"
out="$("$T/Bar.app/Contents/MacOS/ClaudeMultiDesktopBar" --install-update || true)"
lim "a download that does not match its checksum is refused" "not installed: The download does not match the checksum"
if [ "$(version_of "$T/Bar.app")" = 0.0.1 ]; then ok "and the app stays as it was"; else bad "and the app stays as it was"; fi
release "$sum"
out="$("$T/Bar.app/Contents/MacOS/ClaudeMultiDesktopBar" --install-update || true)"
lim "a checked update is installed" "installed 9.9.9"
if [ "$(version_of "$T/Bar.app")" = 9.9.9 ]; then ok "and replaces the app"; else bad "and replaces the app"; fi
if [ ! -e "$T/.claude-multi-desktop-bar-update" ]; then ok "leaving nothing behind"; else bad "leaving nothing behind"; fi
unset CMD_BAR_RELEASES_URL

echo "usage helper"
H="$ROOT/packaging/menubar/usage-helper"
if [ "$(head -1 "$H/BUILT_FROM")" = "$(shasum -a 256 "$H/main.swift" | cut -d' ' -f1)" ]; then
  ok "the usage helper kept in the repository is built from its main.swift"
else
  bad "the usage helper kept in the repository is built from its main.swift (run packaging/menubar/usage-helper/build.sh)"
fi
sig="$(codesign -dvvv "$H/usage-helper" 2>&1)"
if grep -q 'Identifier=io.github.jackson-cmd.claude-multi-desktop.usage' <<< "$sig" && grep -q 'runtime' <<< "$sig"; then
  ok "it has its own identity and the hardened runtime"
else
  bad "it has its own identity and the hardened runtime"
fi
mkdir -p "$T/nosignin"
out="$("$H/usage-helper" 0.1.5 "$T/nosignin")"
lim "an account without a sign-in is answered without the keychain" '"problem":"not signed in"'
resets=$(( $(date +%s) + 7200 ))
cat > "$T/helper" <<EOF2
#!/bin/sh
shift
for f in "\$@"; do
  case "\$f" in
    *Work) printf '{"folder":"%s","limits":[{"key":"five_hour","percent":18,"resets":$resets},{"key":"seven_day","percent":42}]}\n' "\$f" ;;
    *) printf '{"folder":"%s","problem":"Keychain access was not allowed","keychain":true}\n' "\$f" ;;
  esac
done
EOF2
chmod +x "$T/helper"
out="$(CMD_BAR_USAGE_HELPER="$T/helper" "$T/bin/bar" --print-usage)"
lim "the app shows the usage the helper reports" "Claude Work: five_hour 18%, seven_day 42%"
lim "and the problem it reports" "Keychain access was not allowed"

echo "Claude Code sign-in"
# Claude writes to one log for every account; the app learns from it which account a folder holds, whether claude.ai
# called that account's sign-in too old for Claude Code, and whether it wants an approval. The sign-in's date comes
# from the creation date of the account's session cookie.
LOGS="$HOME/Library/Logs/Claude"; mkdir -p "$LOGS"
AW=11111111-1111-4111-8111-111111111111; OW=22222222-2222-4222-8222-222222222222
AT=33333333-3333-4333-8333-333333333333; OT=44444444-4444-4444-8444-444444444444
CLIENT=9d1c250a-e61b-44d9-88ed-5944d1962f5e
now_s=$(date +%s)
log_at() { printf '%s [info] %s\n' "$(date -r $(( now_s - $1 )) '+%Y-%m-%d %H:%M:%S')" "$2" >> "$LOGS/main.log"; }
signed_in_ago() { # FOLDER SECONDS
  rm -f "$1/Cookies"
  sqlite3 "$1/Cookies" "CREATE TABLE meta(key TEXT, value TEXT); INSERT INTO meta VALUES('version','24');
    CREATE TABLE cookies(host_key TEXT, name TEXT, value TEXT, encrypted_value BLOB, creation_utc INTEGER,
      last_access_utc INTEGER);
    INSERT INTO cookies VALUES('.claude.ai','sessionKey','',x'763130',$(( (now_s - $2 + 11644473600) * 1000000 )),1);"
}
signed_in_ago "$SUP/Claude-Work" $(( 10 * 86400 ))
signed_in_ago "$SUP/Claude-Old Team" $(( 3 * 3600 ))
log_at $(( 9 * 86400 )) "Loaded 3 persisted sessions from $SUP/Claude-Work/claude-code-sessions/$AW/$OW"
log_at 86400 "[oauth-v2] fresh exchange failed for orgId=$OW (session_stale_relogin)"
log_at 3600 "[oauth-v2] short-circuiting fresh /authorize on latched session_stale_relogin for cacheKey=acct:$AW|$CLIENT:$OW:https://api.anthropic.com:user:inference"
log_at $(( 5 * 3600 )) "[oauth-v2] fresh exchange failed for orgId=$OT (session_stale_relogin)"   # before its sign-in
log_at $(( 3 * 3600 )) "Loaded 0 persisted sessions from $SUP/Claude-Old Team/local-agent-mode-sessions/$AT/$OT"
log_at 7200 "[oauth-v2] performing fresh /authorize for orgId=$OT"
log_at 7199 "[oauth-v2] fresh exchange failed for orgId=$OT (approval_needed)"
AS=55555555-5555-4555-8555-555555555555; OS=66666666-6666-4666-8666-666666666666   # Spare is closed
log_at 7000 "Loaded 0 persisted sessions from $SUP/Claude-Spare/claude-code-sessions/$AS/$OS"
log_at 6000 "[oauth-v2] fresh exchange failed for orgId=$OS (session_stale_relogin)"
menu="$("$T/bin/bar" --print-menu)"
has "an account whose sign-in is too old for Claude Code turns the menu bar red" "{red: !}]"
has "and is offered first" "Sign In Again to Claude Work for Claude Code…"
has "its line says what Claude Code needs" "Claude Code needs you to sign in again"
has "an account waiting for an approval is offered too" "Approve Claude in Claude Old Team…"
has "and says so" "Claude Code waits for you to approve Claude"
if ! grep -qF "Sign In Again to Claude Spare" <<< "$menu"; then ok "a closed account is not offered"
else bad "a closed account is not offered"; fi
out="$("$T/bin/bar" --check-code-signin)"
lim "a refusal before the current sign-in does not count" "state: Claude Old Team approve"
lim "the user is told to sign in again" "notify: Claude Work: sign in again for Claude Code"
lim "and to approve Claude" "notify: Claude Old Team: approve Claude now"
lim "a closed account is left for when it opens" "state: Claude Spare signin"
if ! grep -q "^notify: Claude Spare" <<< "$out"; then ok "and nothing is told about it"
else bad "and nothing is told about it"; fi
out="$("$T/bin/bar" --check-code-signin)"
if ! grep -q "^notify:" <<< "$out"; then ok "each is told once"; else bad "each is told once"; fi
settings="$("$T/bin/bar" --print-settings)"
hs "Settings shows it in the account list" "Claude Code: sign in again"
hs "and it can be turned off, on at first" "[x] Tell me when Claude Code needs a new sign-in or an approval"
# Work signs in again: Claude has not got its token yet, so a new Code session opens by itself.
signed_in_ago "$SUP/Claude-Work" 600
out="$(CMD_BAR_CODE_BEFORE=signin "$T/bin/bar" --check-code-signin)"
lim "a new sign-in clears what came before it" "state: Claude Work finishing"
lim "and a new Code session opens by itself" "open code session: Claude Work (finishing, by itself)"
# Claude asks for the token and is not refused; Old Team's approval went through.
log_at 300 "[oauth-v2] performing fresh /authorize for orgId=$OW"
log_at 1800 "[oauth-v2] performing fresh /authorize for orgId=$OT"
log_at 1799 "[oauth] handed rotated Code-tab token to 3 running session(s) (fenced 0, CLI too old or started by a launcher 0)"
out="$(CMD_BAR_CODE_BEFORE=signin "$T/bin/bar" --check-code-signin)"
lim "a request for the token that is not refused counts as done" "state: Claude Work fine confirmed"
lim "so does the log line about handing the token to Code sessions" "state: Claude Old Team fine confirmed"
lim "and the user hears it worked" "notify: Claude Code in Claude Work is signed in"
# Right after a sign-in Claude logs the new token with its organization: done at once, no two minutes' wait.
log_at 50 "[oauth-v2] fresh exchange failed for orgId=$OW (approval_needed)"
log_at 10 "[oauth] obtained new token for orgId=$OW, caching"
out="$("$T/bin/bar" --check-code-signin)"
lim "a new token named with its organization counts as done at once" "state: Claude Work fine confirmed"
menu="$("$T/bin/bar" --print-menu)"
if ! grep -qF "{red:" <<< "$menu"; then ok "and the red mark goes away"; else bad "and the red mark goes away"; fi
defaults write "$PREFS" watchCodeSignIn -bool false
log_at 60 "[oauth-v2] fresh exchange failed for orgId=$OT (approval_needed)"
out="$("$T/bin/bar" --check-code-signin)"
if ! grep -q "^notify:" <<< "$out"; then ok "turned off, nothing is told"; else bad "turned off, nothing is told"; fi
defaults delete "$PREFS" watchCodeSignIn
rm -rf "$LOGS" "$SUP/Claude-Work/Cookies" "$SUP/Claude-Old Team/Cookies"
signed_in "$SUP/Claude-Work"; signed_in "$SUP/Claude-Old Team"

STAGE="$HOME/Library/Caches/local.test.claude.ShipIt/update.Zz9/Claude.app"
mkdir -p "$STAGE/Contents/MacOS"; cp "$CLAUDE_APP/Contents/MacOS/Claude" "$STAGE/Contents/MacOS/"; write_info "$STAGE" 1.10.0
menu="$("$T/bin/bar" --print-menu)"
has "a downloaded update shows as an arrow in the menu bar" " ↑]"
has "a downloaded update is offered first" "Update Claude to 1.10.0 and reopen accounts…  ⌘U"

echo
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
