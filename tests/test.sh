#!/usr/bin/env bash
# shellcheck disable=SC2016  # single quotes are intended: these strings must not expand
# Tests for claude-multi-desktop. They run in a throwaway HOME with a fake Claude.app and never open Claude.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOOL="$ROOT/claude-multi-desktop"
T="$(mktemp -d)"
stop_stand_ins() { local p; [ -f "$T/pids" ] || return 0; while read -r p; do kill -9 "$p" 2>/dev/null || true; done < "$T/pids"; }
trap 'stop_stand_ins; rm -rf "$T"' EXIT

export HOME="$T/home" CMD_APPS_DIR="$T/apps" CLAUDE_APP="$T/Claude.app" CLAUDE_CONFIG_DIR="$T/home/.claude" CMD_SYSTEM_APPS="$T/sysapps"
mkdir -p "$HOME/Library/Application Support" "$CLAUDE_APP/Contents/MacOS"
# A stand-in for Claude: it runs until asked to quit, or ignores that when STUBBORN is set. Nothing here opens it,
# except start_claude below. It also ends by itself once its folder is gone or after ten minutes, so that a test run
# that is cut short leaves nothing running.
cat > "$CLAUDE_APP/Contents/MacOS/Claude" <<'EOF'
#!/bin/sh
if [ -n "${STUBBORN:-}" ]; then trap '' TERM; else trap 'exit 0' TERM; fi
n=0; while [ -e "$0" ] && [ "$n" -lt 6000 ]; do sleep 0.1; n=$((n + 1)); done
EOF
chmod +x "$CLAUDE_APP/Contents/MacOS/Claude"
start_claude() { # [ARGS...]: run the stand-in in the background, detached so the system reaps it when it ends
  ( "$CLAUDE_APP/Contents/MacOS/Claude" "$@" >/dev/null 2>&1 & echo $! >> "$T/pids" )
  sleep 0.3
}

pass=0; fail=0
ok()   { pass=$((pass + 1)); printf '  ok    %s\n' "$1"; }
bad()  { fail=$((fail + 1)); printf '  FAIL  %s\n' "$1"; }
check() { # NAME COMMAND...: on failure, the last lines the command printed follow, so a CI log shows why
  local name="$1" out; shift
  if out="$("$@" 2>&1)"; then ok "$name"; else bad "$name"; printf '%s\n' "$out" | tail -3 | sed 's/^/        /'; fi
}
refuse() { local name="$1"; shift; if "$@" >/dev/null 2>&1; then bad "$name"; else ok "$name"; fi; }

echo "claude-multi-desktop tests"

check "version prints" "$TOOL" version
check "help prints" "$TOOL" help

# add
check "add Work" "$TOOL" add Work
APP="$CMD_APPS_DIR/Claude Work.app"
check "launcher is executable" test -x "$APP/Contents/MacOS/launcher"
check "Info.plist is valid" plutil -lint "$APP/Contents/Info.plist"
check "launcher points at its own folder" grep -qF 'user-data-dir="$HOME/Library/Application Support/Claude-Work"' "$APP/Contents/MacOS/launcher"
check "launcher opens a new Claude instance" grep -qF "open -n -a \"$CLAUDE_APP\"" "$APP/Contents/MacOS/launcher"
check "launcher has no absolute home path" bash -c "! grep -qF '$HOME' '$APP/Contents/MacOS/launcher'"
check "icon was drawn" test -s "$APP/Contents/Resources/icon.icns"
check "add a name with a space" "$TOOL" add "Client A" --color '#2E9D6A'
check "add a launcher for the default account" "$TOOL" add Main --default
check "default launcher uses the default folder" grep -qF 'Application Support/Claude"' "$CMD_APPS_DIR/Claude Main.app/Contents/MacOS/launcher"

# refusals
refuse "refuse a duplicate name" "$TOOL" add Work
refuse "refuse a second launcher for the same account" "$TOOL" add Main2 --default
refuse "refuse a slash in the name" "$TOOL" add "a/b"
refuse "refuse a quote in the name" "$TOOL" add 'a"b'
refuse "refuse a dollar sign in the name" "$TOOL" add 'a$b'
refuse "refuse names ending in 3p" "$TOOL" add Team-3p
refuse "refuse a bad colour" "$TOOL" add Blue --color nothex
refuse "refuse an unknown command" "$TOOL" frobnicate
refuse "refuse opening a missing launcher" "$TOOL" open Nobody

# list
out="$("$TOOL" list)"
for n in "Claude Work" "Claude Client A" "Claude Main"; do
  check "list shows $n" grep -qF "$n" <<< "$out"
done

# icons: the Claude icon with a badge, any picture, a new colour later
PB=/usr/libexec/PlistBuddy
plist_val() { "$PB" -c "Print :$2" "$CMD_APPS_DIR/Claude $1.app/Contents/Info.plist" 2>/dev/null; }
check "add with the Claude icon and a badge" "$TOOL" add Badge --icon claude
check "Claude icon was drawn" test -s "$CMD_APPS_DIR/Claude Badge.app/Contents/Resources/icon.icns"
check "icon style is recorded" test "$(plist_val Badge ClaudeMultiDesktopIcon)" = claude
check "add with a picture" "$TOOL" add Picture --icon "$ROOT/site/assets/social.png"
check "picture icon was drawn" test -s "$CMD_APPS_DIR/Claude Picture.app/Contents/Resources/icon.icns"
check "picture style is recorded" test "$(plist_val Picture ClaudeMultiDesktopIcon)" = image
printf 'not a picture\n' > "$T/notes.txt"
refuse "refuse a missing picture" "$TOOL" add Nope --icon "$T/missing.png"
refuse "refuse a file that is not a picture" "$TOOL" add Nope --icon "$T/notes.txt"
check "a refused picture creates no launcher" test ! -e "$CMD_APPS_DIR/Claude Nope.app"
before="$(cksum < "$CMD_APPS_DIR/Claude Badge.app/Contents/Resources/icon.icns")"
check "icon NAME --color" "$TOOL" icon Badge --color 7A5AE0
check "new colour is recorded" test "$(plist_val Badge ClaudeMultiDesktopColor)" = 7A5AE0
check "icon was redrawn" test "$before" != "$(cksum < "$CMD_APPS_DIR/Claude Badge.app/Contents/Resources/icon.icns")"
check "icon NAME --icon letter" "$TOOL" icon Badge --icon letter
check "style changed to letter" test "$(plist_val Badge ClaudeMultiDesktopIcon)" = letter
refuse "refuse a colour for a picture icon" "$TOOL" icon Picture --color 7A5AE0
refuse "refuse icon with nothing to change" "$TOOL" icon Badge
refuse "refuse icon for a missing launcher" "$TOOL" icon Nobody --color 7A5AE0
"$PB" -c "Delete :ClaudeMultiDesktopIcon" -c "Delete :ClaudeMultiDesktopColor" "$CMD_APPS_DIR/Claude Picture.app/Contents/Info.plist"
check "a launcher from 0.1.0 (no recorded style) takes a new colour" "$TOOL" icon Picture --color 2E9D6A

# rename: the launcher gets a new name, the account folder stays
check "rename Badge to Studio" "$TOOL" rename Badge Studio
check "old launcher name is gone" test ! -e "$CMD_APPS_DIR/Claude Badge.app"
check "renamed launcher keeps its account folder" grep -qF 'Application Support/Claude-Badge"' "$CMD_APPS_DIR/Claude Studio.app/Contents/MacOS/launcher"
check "renamed launcher shows its new name" test "$(plist_val Studio CFBundleName)" = "Claude Studio"
check "renamed launcher keeps its colour" test "$(plist_val Studio ClaudeMultiDesktopColor)" = 7A5AE0
check "rename can change only the case" "$TOOL" rename Studio studio
check "case-only rename worked" bash -c 'ls "$1" | grep -qx "Claude studio.app"' _ "$CMD_APPS_DIR"
refuse "refuse renaming onto an existing launcher" "$TOOL" rename studio Picture
refuse "refuse renaming a launcher this tool did not make" "$TOOL" rename Nobody Other2
refuse "refuse a bad new name" "$TOOL" rename studio 'a/b'
refuse "refuse adding a launcher for a folder a renamed launcher uses" "$TOOL" add Badge
out="$("$TOOL" list --names)"
check "list --names prints bare names" grep -qx "studio" <<< "$out"
"$TOOL" remove studio >/dev/null; "$TOOL" remove Picture >/dev/null

# doctor: a launcher whose Claude.app has moved, one that cannot run, a lost icon, a folder whose launcher was removed
check "doctor passes when nothing is wrong" "$TOOL" doctor
MOVED="$CMD_APPS_DIR/Claude Moved.app"
mkdir -p "$T/Old/Claude.app/Contents/MacOS"; cp "$CLAUDE_APP/Contents/MacOS/Claude" "$T/Old/Claude.app/Contents/MacOS/"
CLAUDE_APP="$T/Old/Claude.app" "$TOOL" add Moved >/dev/null
rm -rf "$T/Old"
refuse "doctor finds a launcher whose Claude.app is gone" "$TOOL" doctor
check "list marks that launcher broken" bash -c '"$1" list | grep -Eq "^Claude Moved +broken"' _ "$TOOL"
chmod -x "$MOVED/Contents/MacOS/launcher"
rm "$MOVED/Contents/Resources/icon.icns"
mkdir -p "$HOME/Library/Application Support/Claude-Old"
if out="$("$TOOL" doctor --fix 2>&1)"; then ok "doctor --fix repairs them"; else bad "doctor --fix repairs them"; fi
check "repaired launcher opens the Claude.app found now" grep -qF "open -n -a \"$CLAUDE_APP\"" "$MOVED/Contents/MacOS/launcher"
check "repaired launcher keeps its account folder" grep -qF 'user-data-dir="$HOME/Library/Application Support/Claude-Moved"' "$MOVED/Contents/MacOS/launcher"
check "repaired launcher can run" test -x "$MOVED/Contents/MacOS/launcher"
check "lost icon is drawn again" test -s "$MOVED/Contents/Resources/icon.icns"
check "doctor names a folder whose launcher was removed" grep -qF 'claude-multi-desktop add "Old"' <<< "$out"
check "doctor passes after --fix" "$TOOL" doctor
cp -R "$MOVED" "$CMD_APPS_DIR/Claude Moved copy.app"   # what duplicating the launcher in Finder makes
refuse "doctor finds two launchers for one account" "$TOOL" doctor
rm -rf "$CMD_APPS_DIR/Claude Moved copy.app"; "$TOOL" remove Moved >/dev/null
refuse "refuse an unknown doctor option" "$TOOL" doctor --frobnicate

# quit: the stand-in plays Claude in one account, then in several, then one that will not quit
WORKDIR="$HOME/Library/Application Support/Claude-Work"
start_claude --user-data-dir="$WORKDIR"
check "list shows an open account as open" bash -c '"$1" list | grep -Eq "^Claude Work +open"' _ "$TOOL"
check "quit Work" "$TOOL" quit Work
check "Work is closed" bash -c '! "$1" list | grep -Eq "^Claude Work +open"' _ "$TOOL"
check "quit says when an account is not open" bash -c '"$1" quit Work | grep -q "^Not open Claude Work"' _ "$TOOL"
start_claude --user-data-dir="$WORKDIR"
start_claude --user-data-dir="$HOME/Library/Application Support/Claude-Client A"
start_claude   # the default account, opened the normal way with no flag
check "the default account opened the normal way shows as open" bash -c '"$1" list | grep -Eq "^Claude Main +open"' _ "$TOOL"
check "quit --all" "$TOOL" quit --all
check "every account is closed" bash -c '! "$1" list | grep -q " open "' _ "$TOOL"
check "quit --all with nothing open says so" bash -c '"$1" quit --all | grep -q "No Claude window was open"' _ "$TOOL"
refuse "refuse quit with no name" "$TOOL" quit
refuse "refuse quit for a missing launcher" "$TOOL" quit Nobody
STUBBORN=1 start_claude --user-data-dir="$WORKDIR"
if out="$(CMD_QUIT_WAIT=1 "$TOOL" quit Work 2>&1)"; then bad "quit reports a window that does not close"
elif grep -q "^Running  Claude Work: still open after 1s" <<< "$out"; then ok "quit reports a window that does not close"
else bad "quit reports a window that does not close"; fi
mkdir -p "$WORKDIR"
refuse "never delete the folder of an open account" "$TOOL" remove Work --delete-data --yes
check "folder of the open account survives" test -d "$WORKDIR"
check "and so does its launcher" test -d "$APP"
stop_stand_ins

# remove
mkdir -p "$HOME/Library/Application Support/Claude-Work"
check "remove keeps the account folder by default" "$TOOL" remove Work
check "account folder still there" test -d "$HOME/Library/Application Support/Claude-Work"
check "launcher gone" test ! -e "$APP"
"$TOOL" add Work >/dev/null
check "remove --delete-data --yes deletes the folder" "$TOOL" remove Work --delete-data --yes
check "account folder deleted" test ! -e "$HOME/Library/Application Support/Claude-Work"
"$TOOL" add Gone >/dev/null; mkdir -p "$HOME/Library/Application Support/Claude-Gone"; "$TOOL" remove Gone >/dev/null
refuse "remove without a launcher needs --delete-data" "$TOOL" remove Gone
check "remove --delete-data deletes a folder whose launcher was removed earlier" "$TOOL" remove Gone --delete-data --yes
check "that folder is gone" test ! -e "$HOME/Library/Application Support/Claude-Gone"
mkdir -p "$HOME/Library/Application Support/Claude"
refuse "never delete the default account folder" "$TOOL" remove Main --delete-data --yes
check "default folder survives" test -d "$HOME/Library/Application Support/Claude"
check "a refused remove leaves the launcher too" test -d "$CMD_APPS_DIR/Claude Main.app"
"$TOOL" remove Main >/dev/null
mkdir -p "$CMD_APPS_DIR/Claude Other.app/Contents/MacOS"; printf '#!/bin/bash\n' > "$CMD_APPS_DIR/Claude Other.app/Contents/MacOS/launcher"
refuse "never remove a launcher this tool did not make" "$TOOL" remove Other
check "foreign launcher survives" test -e "$CMD_APPS_DIR/Claude Other.app"

# status and update: the stand-in gets a version and a signature (ad hoc), and Claude "downloads" an update the way
# Squirrel does, into ~/Library/Caches/<bundle id>.ShipIt/update.*/. Reopening is recorded, not done.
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
export CMD_OPEN="$T/record-open" CMD_REOPEN_GAP=0
printf '#!/bin/sh\nprintf "%%s\\n" "$*" >> "%s/opened"\n' "$T" > "$CMD_OPEN"; chmod +x "$CMD_OPEN"
"$TOOL" add Work >/dev/null
SUP="$HOME/Library/Application Support"
mkdir -p "$SUP/Claude-Hand" "$SUP/Claude-Hand-3p"   # an account opened by a launcher made by hand; a folder Claude makes
mkdir -p "$SUP/Claude-Work"
printf '{"version":2,"samples":[{"t":1797000000000,"org":"o","u":{"fh":12,"sd":40}},{"t":1797198671941,"org":"o","u":{"fh":5,"sd":41.6}}]}' \
  > "$SUP/Claude-Work/plan-usage-history.json"
printf '{"version":2,"samples":[{"t":1797111900485,"org":"o","u":{}}]}' > "$SUP/Claude-Hand/plan-usage-history.json"
start_claude --user-data-dir="$SUP/Claude-Work"
out="$("$TOOL" status --tsv)"
check "status --tsv gives the Claude version and no update" grep -qx "claude"$'\t'"$CLAUDE_APP"$'\t'"1.0.0"$'\t' <<< "$out"
check "status --tsv: an open account with its last recorded usage" \
  grep -q "^account"$'\t'"Work"$'\t'"open"$'\t'"$CMD_APPS_DIR/Claude Work.app"$'\t'"$SUP/Claude-Work"$'\t'"[0-9][0-9]*"$'\t'"[0-9A-F]\{6\}"$'\t'"5"$'\t'"42"$'\t'"1797198671"$'\t'"letter"$'\t'"1"$'\t'"$" <<< "$out"
check "status --tsv: an account folder with no launcher of ours, no usage recorded" \
  grep -q "^account"$'\t'"Hand"$'\t'"closed"$'\t'$'\t'"$SUP/Claude-Hand"$'\t'$'\t'"[0-9A-F]\{6\}"$'\t'$'\t'$'\t'"1797111900"$'\t'"letter"$'\t'"0"$'\t'"$" <<< "$out"
check "status leaves out folders Claude makes itself" bash -c '! grep -q "Hand-3p" <<< "$1"' _ "$out"
check "status --tsv: Claude's own folder, opened the normal way" grep -q "^account"$'\t'"(default)"$'\t'"closed"$'\t'$'\t'"$SUP/Claude"$'\t' <<< "$out"
mkdir -p "$CMD_SYSTEM_APPS/Claude Team.app/Contents/MacOS"   # a launcher made by hand for Claude's own folder
printf '#!/bin/bash\nexec open -n -a "%s" --args --user-data-dir="$HOME/Library/Application Support/Claude"\n' "$CLAUDE_APP" \
  > "$CMD_SYSTEM_APPS/Claude Team.app/Contents/MacOS/launcher"
check "status names an account after a launcher made by hand" bash -c '"$1" status --tsv | grep -q "^account	Team	closed	$2	$3	"' \
  _ "$TOOL" "$CMD_SYSTEM_APPS/Claude Team.app" "$SUP/Claude"
rm -rf "$CMD_SYSTEM_APPS"
check "status shows usage for people" bash -c '"$1" status | grep -Eq "^Claude Work +open +5% +42% +[A-Z][a-z]{2}"' _ "$TOOL"
check "update --check with nothing downloaded" bash -c '"$1" update --check | grep -q "no newer update has been downloaded"' _ "$TOOL"
check "update with nothing downloaded quits nothing" "$TOOL" update --yes
check "the account is still open" bash -c '"$1" status --tsv | grep -q "^account.Work.open"' _ "$TOOL"

STAGE="$HOME/Library/Caches/local.test.claude.ShipIt/update.Ab12Cd/Claude.app"
mkdir -p "$STAGE/Contents/MacOS" "$STAGE/Contents/Resources"
cp "$CLAUDE_APP/Contents/MacOS/Claude" "$STAGE/Contents/MacOS/Claude"; touch "$STAGE/Contents/Resources/new-version"
write_info "$STAGE" 1.10.0
"$PB" -c "Add :updateBundleURL string file://${STAGE// /%20}/" -c "Add :bundleIdentifier string local.test.claude" \
  "$HOME/Library/Caches/local.test.claude.ShipIt/ShipItState.plist" >/dev/null
check "status --tsv names the downloaded update" bash -c '"$1" status --tsv | grep -qx "claude.*.1\.0\.0.1\.10\.0"' _ "$TOOL"
check "update --check names the downloaded update" bash -c '"$1" update --check | grep -q "Claude 1.10.0 has been downloaded"' _ "$TOOL"
refuse "update needs --yes when it cannot ask" bash -c '"$1" update < /dev/null' _ "$TOOL"
printf '#!/bin/bash\n"$@"\n' > "$CLAUDE_APP/Contents/MacOS/run-inside"; chmod +x "$CLAUDE_APP/Contents/MacOS/run-inside"
if out="$("$CLAUDE_APP/Contents/MacOS/run-inside" bash -c '"$1" update --yes' _ "$TOOL" 2>&1)"; then bad "update refuses to run inside Claude"
elif grep -q "runs inside Claude" <<< "$out"; then ok "update refuses to run inside Claude"; else bad "update refuses to run inside Claude"; fi
rm "$CLAUDE_APP/Contents/MacOS/run-inside"; write_info "$CLAUDE_APP" 1.0.0
check "and quits nothing" bash -c '"$1" status --tsv | grep -q "^account.Work.open"' _ "$TOOL"
echo tampered >> "$STAGE/Contents/MacOS/Claude"
refuse "update refuses an update whose signature is broken" "$TOOL" update --yes
check "nothing was quit for it" bash -c '"$1" status --tsv | grep -q "^account.Work.open"' _ "$TOOL"
write_info "$STAGE" 1.10.0
"$TOOL" quit Work >/dev/null
STUBBORN=1 start_claude --user-data-dir="$SUP/Claude-Work"
refuse "update stops when a window will not close" env CMD_QUIT_WAIT=1 "$TOOL" update --yes
check "and leaves Claude as it was" test "$("$PB" -c "Print :CFBundleShortVersionString" "$CLAUDE_APP/Contents/Info.plist")" = 1.0.0
stop_stand_ins; sleep 0.3; : > "$T/pids"
rm -f "$T/opened"
start_claude --user-data-dir="$SUP/Claude-Work"
start_claude --user-data-dir="$SUP/Claude-Hand"
start_claude   # the default account, opened the normal way
if out="$("$TOOL" update --yes 2>&1)"; then ok "update installs the downloaded update"; else bad "update installs the downloaded update"; printf '%s\n' "$out"; fi
check "Claude.app is the new version" test "$("$PB" -c "Print :CFBundleShortVersionString" "$CLAUDE_APP/Contents/Info.plist")" = 1.10.0
check "it is the downloaded bundle" test -e "$CLAUDE_APP/Contents/Resources/new-version"
check "the download is used up" test ! -e "$STAGE"
check "no old copy is left beside Claude.app" bash -c '! ls -A "$1" | grep -q claude-multi-desktop-update' _ "$T"
check "every account was quit first" bash -c '! "$1" status --tsv | grep -q "^account.[^	]*.open."' _ "$TOOL"
check "update reports the versions" grep -q "^Updated  Claude 1.0.0 -> 1.10.0" <<< "$out"
check "the launcher's account is reopened" grep -qxF "$CMD_APPS_DIR/Claude Work.app" "$T/opened"
check "the hand-made account is reopened with its folder" grep -qxF -- "-n -a $CLAUDE_APP --args --user-data-dir=$SUP/Claude-Hand" "$T/opened"
check "the default account is reopened" grep -qxF -- "-n -a $CLAUDE_APP" "$T/opened"
check "three accounts reopened, no more" test "$(wc -l < "$T/opened" | tr -d ' ')" = 3
check "update afterwards finds nothing to install" bash -c '"$1" update --check | grep -q "Claude 1.10.0 is installed and no newer"' _ "$TOOL"
refuse "refuse an unknown update option" "$TOOL" update --frobnicate

# Claude closes an account that sat idle to install a downloaded update, and writes so in its log; with another account
# open the update does not go in and the account stays closed. The menu bar app then runs update --if-closed-for-update.
LOGS="$HOME/Library/Logs/Claude"; mkdir -p "$LOGS"
log_line() { printf '%s [info] %s\n' "$(date -r "$1" '+%Y-%m-%d %H:%M:%S')" "$2" >> "$LOGS/main.log"; }
now="$(date +%s)"
log_line $((now - 600)) "beforeQuitForUpdate handler fired, going down for update"   # before the account was last seen open
start_claude --user-data-dir="$SUP/Claude-Work"
rm -f "$T/opened"
check "an account closed with no update in Claude's log since: nothing to do" \
  bash -c '"$1" update --if-closed-for-update "$2" --since "$3" | grep -q "did not close Claude Hand to install an update"' \
  _ "$TOOL" "$SUP/Claude-Hand" $((now - 60))
refuse "update --check says so in its exit status" "$TOOL" update --check --if-closed-for-update "$SUP/Claude-Hand" --since $((now - 60))
check "the other account stays open" bash -c '"$1" status --tsv | grep -q "^account.Work.open"' _ "$TOOL"
check "and nothing is reopened" test ! -e "$T/opened"
log_line "$now" "[stealth-update] Triggering stealth update after idle timeout"
log_line "$now" "beforeQuitForUpdate handler fired, going down for update"
check "update --check finds that Claude closed the account for an update" \
  bash -c '"$1" update --check --if-closed-for-update "$2" --since "$3" | grep -q "Claude closed Claude Hand to install an update"' \
  _ "$TOOL" "$SUP/Claude-Hand" $((now - 60))
check "with no update left to install, the account just opens again" \
  "$TOOL" update --if-closed-for-update "$SUP/Claude-Hand" --since $((now - 60))
check "with its folder" grep -qxF -- "-n -a $CLAUDE_APP --args --user-data-dir=$SUP/Claude-Hand" "$T/opened"
check "and the other account is not quit" bash -c '"$1" status --tsv | grep -q "^account.Work.open"' _ "$TOOL"
STAGE="$HOME/Library/Caches/local.test.claude.ShipIt/update.Ef34Gh/Claude.app"
mkdir -p "$STAGE/Contents/MacOS"; cp "$CLAUDE_APP/Contents/MacOS/Claude" "$STAGE/Contents/MacOS/Claude"; write_info "$STAGE" 1.11.0
rm -f "$T/opened"
check "with an update waiting, every account is updated" "$TOOL" update --if-closed-for-update "$SUP/Claude-Hand" --since $((now - 60))
check "Claude.app is the newer version" test "$("$PB" -c "Print :CFBundleShortVersionString" "$CLAUDE_APP/Contents/Info.plist")" = 1.11.0
check "the other account was quit for it" bash -c '! "$1" status --tsv | grep -q "^account.Work.open"' _ "$TOOL"
check "and is reopened" grep -qxF "$CMD_APPS_DIR/Claude Work.app" "$T/opened"
check "the account Claude closed is reopened too" grep -qxF -- "-n -a $CLAUDE_APP --args --user-data-dir=$SUP/Claude-Hand" "$T/opened"
check "two accounts reopened, no more" test "$(wc -l < "$T/opened" | tr -d ' ')" = 2
refuse "refuse --since without --if-closed-for-update" "$TOOL" update --since "$now"
refuse "refuse an account folder that does not exist" "$TOOL" update --if-closed-for-update "$SUP/Claude-Nobody"
rm -rf "$LOGS"
"$TOOL" remove Work >/dev/null; rm -rf "$SUP/Claude-Hand" "$SUP/Claude-Hand-3p"

# peers: two live sessions (this shell's pid and its parent's) recorded by two different accounts
mkdir -p "$CLAUDE_CONFIG_DIR/sessions" \
  "$HOME/Library/Application Support/Claude/claude-code-sessions" \
  "$HOME/Library/Application Support/Claude-Personal/claude-code-sessions"
printf '{"pid":%s,"hostSessionId":"local_aaa111","status":"idle","name":"paper review"}' $$ > "$CLAUDE_CONFIG_DIR/sessions/$$.json"
printf '{"pid":%s,"hostSessionId":"local_bbb222","status":"busy","name":"trip planning","extra":null}' "$PPID" > "$CLAUDE_CONFIG_DIR/sessions/$PPID.json"
printf '{"pid":999999,"hostSessionId":"local_ccc333","status":"idle","name":"long gone"}' > "$CLAUDE_CONFIG_DIR/sessions/999999.json"
printf '{"sessionId":"aaa111"}' > "$HOME/Library/Application Support/Claude/claude-code-sessions/a.json"
printf '{"sessionId":"bbb222"}' > "$HOME/Library/Application Support/Claude-Personal/claude-code-sessions/b.json"
out="$("$TOOL" peers)"
check "peers maps a session to the default account" grep -Eq '^default +idle +paper review' <<< "$out"
check "peers maps a session to the Personal account" grep -Eq '^Personal +busy +trip planning' <<< "$out"
check "peers skips sessions whose process has ended" bash -c "! grep -q 'long gone' <<< \"\$1\"" _ "$out"
check "peers says a session's name is its address" grep -q "A session's name is its address" <<< "$out"
tsv="$("$TOOL" peers --tsv)"
check "peers --tsv gives the account folder of each session" grep -qF "session	$HOME/Library/Application Support/Claude-Personal	Personal	busy	trip planning" <<< "$tsv"
check "peers --tsv labels Claude's own folder default" grep -qF "	default	idle	paper review" <<< "$tsv"
check "peers --tsv prints only records" bash -c '[ "$(grep -vc "^session	" <<< "$1")" = 0 ]' _ "$tsv"
check "peers --tsv rejects other arguments" bash -c '! "$1" peers --json 2>/dev/null' _ "$TOOL"
check "peers --tsv prints nothing when no session runs" bash -c '[ -z "$(CLAUDE_CONFIG_DIR="$2" "$1" peers --tsv)" ]' _ "$TOOL" "$T/empty-claude"

# separate: an account with a Claude Code folder of its own, and share, which takes it back to the shared one
C="$CLAUDE_CONFIG_DIR"; S="$HOME/.claude-solo"; SOLO="$SUP/Claude-Solo"
"$TOOL" add Solo >/dev/null
[ -d "$CMD_APPS_DIR/Claude Main.app" ] || "$TOOL" add Main --default >/dev/null
L="$CMD_APPS_DIR/Claude Solo.app/Contents/MacOS/launcher"
sid=11111111-aaaa-bbbb-cccc-000000000001; other=22222222-aaaa-bbbb-cccc-000000000002
mkdir -p "$SOLO/claude-code-sessions/u/o" "$C/projects/-work/$sid/subagents" "$C/projects/-work/memory" "$C/projects/-home/memory/deep" \
  "$C/file-history/$sid" "$C/skills/hello" "$C/plugins" "$C/scheduled-tasks/brief" "$C/scheduled-tasks/not-its-own" "$T/dotfiles"
printf '{"sessionId":"local_solo1","cliSessionId":"%s"}' "$sid" > "$SOLO/claude-code-sessions/u/o/local_solo1.json"
printf '{"scheduledTasks":[{"id":"brief","filePath":"%s/scheduled-tasks/brief/SKILL.md"}]}' "$C" > "$SOLO/claude-code-sessions/u/o/scheduled-tasks.json"
echo 'first turn' > "$C/projects/-work/$sid.jsonl"; echo 'private to another account' > "$C/projects/-work/$other.jsonl"
echo sub > "$C/projects/-work/$sid/subagents/a.jsonl"; echo v1 > "$C/file-history/$sid/f@v1"
echo remember > "$C/projects/-work/memory/MEMORY.md"; echo deep > "$C/projects/-home/memory/deep/note.md"
echo skill > "$C/skills/hello/SKILL.md"; echo rules > "$T/dotfiles/CLAUDE.md"; ln -s "$T/dotfiles/CLAUDE.md" "$C/CLAUDE.md"
echo '{"model":"opus"}' > "$C/settings.json"; echo typed > "$C/history.jsonl"
echo brief > "$C/scheduled-tasks/brief/SKILL.md"; echo no > "$C/scheduled-tasks/not-its-own/SKILL.md"
printf '{"p":[{"installPath":"%s/plugins/cache/x"}]}' "$C" > "$C/plugins/installed_plugins.json"
printf '{"oauthAccount":{"emailAddress":"me@example.com"},"mcpServers":{"notes":{"command":"notes-mcp"}}}' > "$C/.claude.json"

check "a launcher sets no Claude Code folder until asked to" bash -c '! grep -q CLAUDE_CONFIG_DIR "$1"' _ "$L"
check "refuse to separate the default account" bash -c '! "$1" separate Main 2> "$2" && grep -q "always uses ~/.claude" "$2"' _ "$TOOL" "$T/err"
refuse "refuse to separate an account without a launcher" "$TOOL" separate Nobody
start_claude --user-data-dir="$SOLO"
refuse "refuse to separate an account that is open" "$TOOL" separate Solo
refuse "and leave nothing behind" test -e "$S"
"$TOOL" quit Solo >/dev/null
out="$("$TOOL" separate Solo)"
check "separate says where its Claude Code is" grep -qF "Claude Solo now has its own Claude Code in ~/.claude-solo" <<< "$out"
check "and that it copied the account's one session" grep -q "^Sessions  1 of its own copied" <<< "$out"
check "the launcher starts Claude with that folder" grep -qF -- '--env CLAUDE_CONFIG_DIR="$HOME/.claude-solo" --args --user-data-dir="$HOME/Library/Application Support/Claude-Solo"' "$L"
check "only the user can read the folder" test "$(stat -f %Lp "$S")" = 700
check "its session comes along" grep -q 'first turn' "$S/projects/-work/$sid.jsonl"
check "with what its subagents wrote" test -f "$S/projects/-work/$sid/subagents/a.jsonl"
check "and the versions rewinding needs" test -f "$S/file-history/$sid/f@v1"
refuse "sessions of other accounts do not" test -e "$S/projects/-work/$other.jsonl"
refuse "nor does the prompt history" test -e "$S/history.jsonl"
check "its scheduled task comes along" test -f "$S/scheduled-tasks/brief/SKILL.md"
refuse "scheduled tasks of other accounts do not" test -e "$S/scheduled-tasks/not-its-own"
check "skills and settings are copied" bash -c 'cmp "$1/skills/hello/SKILL.md" "$2/skills/hello/SKILL.md" && cmp "$1/settings.json" "$2/settings.json"' _ "$C" "$S"
check "memory is copied" bash -c 'grep -q remember "$1/projects/-work/memory/MEMORY.md" && grep -q deep "$1/projects/-home/memory/deep/note.md"' _ "$S"
check "a CLAUDE.md that is a link becomes a file of its own" bash -c '[ ! -L "$1/CLAUDE.md" ] && grep -q rules "$1/CLAUDE.md"' _ "$S"
check "plugins point at the copy" grep -qF "$S/plugins/cache/x" "$S/plugins/installed_plugins.json"
check "MCP servers are copied" grep -q notes-mcp "$S/.claude.json"
check "without sign-in details" bash -c '! grep -q oauthAccount "$1"' _ "$S/.claude.json"
check "readable by the user only" test "$(stat -f %Lp "$S/.claude.json")" = 600
check "the shared folder keeps the originals" test -f "$C/projects/-work/$sid.jsonl"
check "separate twice changes nothing" bash -c '"$1" separate Solo | grep -q "already has its own"' _ "$TOOL"
check "status --tsv ends with the account's own folder" grep -qE "^account	Solo	.*	1	$S\$" <<< "$("$TOOL" status --tsv)"
check "and with nothing for an account that shares" grep -qE "^account	Main	.*	1	\$" <<< "$("$TOOL" status --tsv)"
check "doctor finds nothing wrong" bash -c '"$1" doctor | grep -q "with its own Claude Code in ~/.claude-solo"' _ "$TOOL"

# The real thing: the launcher passes the folder on, and one opened from a session of a separate account does not leak it.
mkdir -p "$T/stub"; printf '#!/bin/sh\nprintf "%%s\\n" "config=${CLAUDE_CONFIG_DIR-none}" "$@" > "%s/launched"\n' "$T" > "$T/stub/open"; chmod +x "$T/stub/open"
PATH="$T/stub:$PATH" "$L"
check "opening the launcher hands Claude the folder" grep -qxF "CLAUDE_CONFIG_DIR=$S" "$T/launched"
CLAUDE_CONFIG_DIR="$S" PATH="$T/stub:$PATH" "$TOOL" open Main
check "opening another account from its session does not" grep -qx "config=none" "$T/launched"

# peers: the session of a separate account is listed from its own folder, and marked
mkdir -p "$S/sessions"
printf '{"pid":%s,"hostSessionId":"local_solo1","status":"idle","name":"quiet work"}' "$$" > "$S/sessions/$$.json"
printf '{"pid":%s,"status":"idle","name":"from a terminal"}' "$PPID" > "$C/sessions/$PPID.json"
out="$("$TOOL" peers)"
check "peers lists the sessions of a separate account" grep -Eq '^Solo +idle +quiet work  \(separate\)$' <<< "$out"
check "and still those of the shared folder" grep -Eq '^default +idle +paper review$' <<< "$out"
check "a session started in a terminal is labelled so" grep -Eq '^terminal +idle +from a terminal$' <<< "$out"
check "peers says what separate means" grep -q "message only each other" <<< "$out"
check "peers --tsv marks the session" grep -qE "^session	$SOLO	Solo	idle	quiet work	$$	1\$" <<< "$("$TOOL" peers --tsv)"
rm -rf "$S/sessions" "$C/sessions/$PPID.json"

# The choice belongs to the account, not to its launcher.
"$TOOL" rename Solo Duo >/dev/null
L="$CMD_APPS_DIR/Claude Duo.app/Contents/MacOS/launcher"
check "a renamed account stays separate" grep -qF '.claude-solo"' "$L"
sed -i '' 's/ --env CLAUDE_CONFIG_DIR="[^"]*"//' "$L"
check "doctor notices a launcher that lost the folder" bash -c '! "$1" doctor > "$2" && grep -q "PROBLEM.*Claude Duo: its launcher does not open it with" "$2"' _ "$TOOL" "$T/doc"
check "and --fix puts it back" bash -c '"$1" doctor --fix >/dev/null; grep -qF ".claude-solo\"" "$2"' _ "$TOOL" "$L"
"$TOOL" remove Duo >/dev/null
check "a new launcher for the account is separate again" bash -c '"$1" add Solo | grep -qF "~/.claude-solo is used again"' _ "$TOOL"
L="$CMD_APPS_DIR/Claude Solo.app/Contents/MacOS/launcher"
check "and starts Claude with its folder" grep -qF '.claude-solo"' "$L"
mkdir -p "$CMD_SYSTEM_APPS/Claude Solo.app/Contents/MacOS"
printf 'exec open -n -a "%s" --args --user-data-dir="$HOME/Library/Application Support/Claude-Solo"\n' "$CLAUDE_APP" > "$CMD_SYSTEM_APPS/Claude Solo.app/Contents/MacOS/launcher"
check "doctor points out another launcher that ignores the choice" bash -c '"$1" doctor | grep -q "opens Claude Solo too, but with the shared Claude Code"' _ "$TOOL"
rm -rf "$CMD_SYSTEM_APPS/Claude Solo.app"

# share: work done while separate comes back; newer files win in either direction.
touch -t 202001010000 "$C/projects/-work/$sid.jsonl"; echo 'second turn' >> "$S/projects/-work/$sid.jsonl"
new=33333333-aaaa-bbbb-cccc-000000000003; mkdir -p "$S/projects/-new"; echo 'made while separate' > "$S/projects/-new/$new.jsonl"
printf '{"cliSessionId": "%s"}' "$new" > "$SOLO/claude-code-sessions/u/o/local_solo2.json"
echo 'private memory' > "$S/projects/-work/memory/MEMORY.md"
start_claude --user-data-dir="$SOLO"
refuse "refuse to share an account that is open" "$TOOL" share Solo
"$TOOL" quit Solo >/dev/null
out="$("$TOOL" share Solo)"
check "share copies its sessions back" grep -q "^Sessions  2 copied back" <<< "$out"
check "with the turns added meanwhile" grep -q 'second turn' "$C/projects/-work/$sid.jsonl"
check "and the sessions made meanwhile" test -f "$C/projects/-new/$new.jsonl"
check "but not its memory" grep -qx remember "$C/projects/-work/memory/MEMORY.md"
check "the launcher uses the shared folder again" bash -c '! grep -q CLAUDE_CONFIG_DIR "$1"' _ "$L"
check "share twice changes nothing" bash -c '"$1" share Solo | grep -q "already uses the shared"' _ "$TOOL"
echo 'third turn' >> "$C/projects/-work/$sid.jsonl"; touch -t 203001010000 "$C/projects/-work/$sid.jsonl"
out="$("$TOOL" separate Solo)"
check "separating it again brings back its own setup" grep -q "^Setup     the one it had there before" <<< "$out"
check "with its memory untouched" grep -q 'private memory' "$S/projects/-work/memory/MEMORY.md"
check "and the turns added while it shared" grep -q 'third turn' "$S/projects/-work/$sid.jsonl"

# Folders and accounts of the same name, an empty start, and removal.
mkdir -p "$HOME/.claude-team"; echo mine > "$HOME/.claude-team/keep"
"$TOOL" add Team >/dev/null
check "a folder of the same name made by someone else is left alone" bash -c '"$1" separate Team --empty | grep -qF "~/.claude-team-2" && [ "$(ls -A "$2/.claude-team")" = keep ]' _ "$TOOL" "$HOME"
check "--empty copies no setup" test "$(ls -A "$HOME/.claude-team-2")" = .claude-multi-desktop
refuse "refuse an unknown option" "$TOOL" separate Team --all
mkdir -p "$SUP/Claude-Team"
check "remove keeps the account's Claude Code" bash -c '"$1" remove Team >/dev/null && [ -d "$2/.claude-team-2" ]' _ "$TOOL" "$HOME"
check "--delete-data deletes it with the account" bash -c '"$1" remove Team --delete-data --yes | grep -q "Deleted  $2/.claude-team-2" && [ ! -e "$2/.claude-team-2" ]' _ "$TOOL" "$HOME"
check "and never the folder someone else made" test -f "$HOME/.claude-team/keep"
check "nor the shared one" test -f "$C/settings.json"
"$TOOL" remove Solo --delete-data --yes >/dev/null
rm -rf "$HOME/.claude-team" "$C/projects" "$C/skills" "$C/plugins"

# bar: opens the menu bar app wherever it is installed, and says where to get it when it is not.
rm -f "$T/opened"
check "bar says where to get the menu bar app when it is not installed" bash -c \
  'export CMD_SYSTEM_APPS="$2"; if "$1" bar >/dev/null 2>&1; then exit 1; fi; "$1" bar 2>&1 | grep -q releases/latest' \
  _ "$TOOL" "$T/none"
mkdir -p "$CMD_APPS_DIR/Claude Multi Desktop Bar.app/Contents/MacOS"
check "bar opens the menu bar app" "$TOOL" bar
check "the app it opened is the menu bar app" grep -q "Claude Multi Desktop Bar.app$" "$T/opened"
rm -rf "$CMD_APPS_DIR/Claude Multi Desktop Bar.app"
check "add mentions the menu bar app when it is not installed" bash -c \
  'CMD_SYSTEM_APPS="$2" "$1" add Hinted | grep -q "bar --install"' _ "$TOOL" "$T/none"
"$TOOL" remove Hinted >/dev/null
mkdir -p "$CMD_APPS_DIR/Claude Multi Desktop Bar.app/Contents/MacOS"
check "and not when it is" bash -c '! CMD_SYSTEM_APPS="$2" "$1" add Hinted | grep -q "bar --install"' _ "$TOOL" "$T/none"
"$TOOL" remove Hinted >/dev/null
rm -rf "$CMD_APPS_DIR/Claude Multi Desktop Bar.app"
mkdir -p "$T/dmg/Claude Multi Desktop Bar.app/Contents/MacOS"
printf '#!/bin/sh\n' > "$T/dmg/Claude Multi Desktop Bar.app/Contents/MacOS/ClaudeMultiDesktopBar"; chmod +x "$T/dmg/Claude Multi Desktop Bar.app/Contents/MacOS/ClaudeMultiDesktopBar"
hdiutil create -quiet -volname bar -srcfolder "$T/dmg" -fs HFS+ -format UDZO "$T/bar.dmg"
rm -f "$T/opened"
check "bar --install downloads the menu bar app to ~/Applications" \
  env CMD_SYSTEM_APPS="$T/none" CMD_BAR_URL="file://$T/bar.dmg" "$TOOL" bar --install
check "and installs it there" test -x "$CMD_APPS_DIR/Claude Multi Desktop Bar.app/Contents/MacOS/ClaudeMultiDesktopBar"
check "and opens it" grep -q "$CMD_APPS_DIR/Claude Multi Desktop Bar.app$" "$T/opened"
check "bar --install again updates that copy" env CMD_SYSTEM_APPS="$T/none" CMD_BAR_URL="file://$T/bar.dmg" "$TOOL" bar --install
refuse "bar --install says so when the download fails" env CMD_SYSTEM_APPS="$T/none" CMD_BAR_URL="file://$T/missing.dmg" "$TOOL" bar --install
rm -rf "$CMD_APPS_DIR/Claude Multi Desktop Bar.app"
# The bash that ships with macOS, in a UTF-8 locale, reads "$VERSION…" as a variable named VERSION plus the first byte
# of "…", so a variable is never followed directly by a character outside ASCII.
if perl -ne 'exit 1 if /\$[A-Za-z_][A-Za-z0-9_]*[\x80-\xff]/' "$TOOL"; then
  ok "no variable is followed directly by a character outside ASCII"
else
  bad "no variable is followed directly by a character outside ASCII (write \${NAME})"
fi

echo
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
