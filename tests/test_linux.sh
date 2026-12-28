#!/usr/bin/env bash
# Tests for claude-multi-desktop on Linux. They run in a throwaway HOME with a stand-in for Claude Desktop, so they need
# no desktop and never open Claude. tests/real_linux.sh does the same with the real one.
set -euo pipefail
[ "$(uname -s)" = Linux ] || { echo "these tests are for Linux; on macOS run tests/test.sh"; exit 1; }

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOOL="$ROOT/claude-multi-desktop"
T="$(mktemp -d)"
trap 'pkill -9 -f "$T/bin/claude-desktop" 2>/dev/null || true; rm -rf "$T"' EXIT
unset CLAUDE_CONFIG_DIR CLAUDE_APP CMD_APPS_DIR XDG_CONFIG_HOME XDG_DATA_HOME
export HOME="$T/home" PATH="$T/bin:$PATH" DISPLAY=:99
mkdir -p "$HOME/.config" "$T/bin"
# The stand-in writes down the Claude Code folder it was given and runs until asked to quit.
cat > "$T/bin/claude-desktop" <<'EOT'
#!/bin/bash
dir="$HOME/.config/Claude"; for a in "$@"; do case "$a" in --user-data-dir=*) dir="${a#*=}" ;; esac; done
mkdir -p "$dir"; printf '%s\n' "${CLAUDE_CONFIG_DIR:-shared}" > "$dir/started-with"
if [ -e "$HOME/stubborn" ]; then trap '' TERM; else trap 'exit 0' TERM; fi
for _ in $(seq 600); do sleep 0.1; done
EOT
chmod +x "$T/bin/claude-desktop"

pass=0; fail=0
ok()   { pass=$((pass + 1)); printf '  ok    %s\n' "$1"; }
bad()  { fail=$((fail + 1)); printf '  FAIL  %s\n' "$1"; }
check() { local name="$1" out; shift; if out="$("$@" 2>&1)"; then ok "$name"; else bad "$name"; printf '%s\n' "$out" | tail -4 | sed 's/^/        /'; fi; }
refuse() { local name="$1"; shift; if "$@" >/dev/null 2>&1; then bad "$name"; else ok "$name"; fi; }
says() { local name="$1" want="$2" out; shift 2; out="$("$@" 2>&1 || true)"; if grep -qE -- "$want" <<< "$out"; then ok "$name"; else bad "$name"; printf '%s\n' "$out" | head -8 | sed 's/^/        /'; fi; }
wait_for() { local _; for _ in $(seq 50); do [ ! -e "$1" ] || return 0; sleep 0.1; done; return 1; }
MENU="$HOME/.local/share/applications"
entry() { printf '%s/claude-multi-desktop.%s.desktop' "$MENU" "$1"; }

echo "claude-multi-desktop tests (Linux)"
check "version prints" "$TOOL" version
says "help names both systems" "on macOS and Linux" "$TOOL" help

# add
check "add Work" "$TOOL" add Work
W="$(entry Work)"
check "the launcher starts Claude with the account's folder" grep -qxF "Exec=\"$T/bin/claude-desktop\" \"--user-data-dir=$HOME/.config/Claude-Work\"" "$W"
check "the launcher shows the account's name" grep -qx "Name=Claude Work" "$W"
check "its icon is there" test -s "$(sed -n 's/^Icon=//p' "$W")"
check "add a name with a space and a colour" "$TOOL" add "Client A" --color '#2E9D6A'
check "the space is a dot in the file name" test -f "$(entry Client.A)"
check "the colour is recorded and drawn" grep -q 'fill="#2E9D6A"' "$HOME/.local/share/claude-multi-desktop/icons/claude-multi-desktop.Client.A.svg"
check "add a launcher for the default account" "$TOOL" add Main --default
check "it opens Claude's own folder" grep -qF -- "--user-data-dir=$HOME/.config/Claude\"" "$(entry Main)"
if command -v desktop-file-validate >/dev/null; then check "the menu entries are valid" desktop-file-validate "$MENU"/*.desktop; fi
refuse "refuse a duplicate name" "$TOOL" add Work
refuse "refuse a second launcher for the default account" "$TOOL" add Main2 --default
refuse "refuse a slash in the name" "$TOOL" add 'a/b'
refuse "refuse a dot in the name" "$TOOL" add 'a.b'
refuse "refuse a bad colour" "$TOOL" add Blue --color nothex
says "list shows a name with a space" '^Claude Client A +- +~/.config/Claude-Client A$' "$TOOL" list
says "list --names" '^Client A$' "$TOOL" list --names

# icons
printf 'not a picture\n' > "$T/notes.txt"
refuse "refuse a file that is not a picture" "$TOOL" add Nope --icon "$T/notes.txt"
check "add with a picture" "$TOOL" add Picture --icon "$ROOT/site/assets/social.png"
check "the picture is in the icon" grep -q 'data:image/png;base64,' "$HOME/.local/share/claude-multi-desktop/icons/claude-multi-desktop.Picture.svg"
check "icon --color" "$TOOL" icon Work --color 7A5AE0
check "the launcher is unchanged by a new icon" grep -qF -- "--user-data-dir=$HOME/.config/Claude-Work\"" "$W"
check "the new colour is recorded" grep -qx "X-ClaudeMultiDesktopColor=7A5AE0" "$W"

# rename and remove
check "rename" "$TOOL" rename Picture "Photo Lab"
check "the renamed launcher keeps its account" grep -qF -- "Claude-Picture\"" "$(entry Photo.Lab)"
check "it keeps its picture" test -s "$(sed -n 's/^Icon=//p' "$(entry Photo.Lab)")"
check "the old launcher is gone" test ! -e "$(entry Picture)"
check "remove" "$TOOL" remove "Photo Lab"
check "its icon went too" test ! -e "$HOME/.local/share/claude-multi-desktop/icons/claude-multi-desktop.Photo.Lab.svg"

# open, status and quit
check "open Work" "$TOOL" open Work
check "Claude started" wait_for "$HOME/.config/Claude-Work/started-with"
says "list shows it open" '^Claude Work +open' "$TOOL" list
says "the others are not" '^Claude Client A +- ' "$TOOL" list
check "add an account whose name begins another's" "$TOOL" add Client
check "open Client A" "$TOOL" open "Client A"
check "Client A started" wait_for "$HOME/.config/Claude-Client A/started-with"
says "only Client A is open, not Client" '^Claude Client +- ' "$TOOL" list
( claude-desktop >/dev/null 2>&1 & ); check "Claude opened the normal way" wait_for "$HOME/.config/Claude/started-with"
says "is the default account" '^Claude Main +open' "$TOOL" list
now="$(date +%s)"
printf '{"samples":[{"t":%s000,"u":{"fh":12.4,"sd":57}}]}\n' "$now" > "$HOME/.config/Claude-Work/plan-usage-history.json"
says "status shows recorded usage" '^Claude Work +open +12% +57% ' "$TOOL" status
# shellcheck disable=SC2016
check "status --tsv has 13 fields for each account" bash -c '"$1" status --tsv | awk -F"\t" "\$1 == \"account\" && NF != 13 { bad = 1 } END { exit bad }"' _ "$TOOL"
refuse "refuse to delete an account that is open" "$TOOL" remove "Client A" --delete-data --yes
check "quit Work" "$TOOL" quit Work
says "Work is closed" '^Claude Work +- ' "$TOOL" list
says "Client A is still open" '^Claude Client A +open' "$TOOL" list
check "quit --all" "$TOOL" quit --all
says "everything is closed" 'No Claude window was open' "$TOOL" quit --all
touch "$HOME/stubborn"; "$TOOL" open Work; sleep 0.5
refuse "quit says so when Claude does not close" env CMD_QUIT_WAIT=1 "$TOOL" quit Work
rm "$HOME/stubborn"; pkill -9 -f "$T/bin/claude-desktop" || true; sleep 0.2

# separate and share
C="$HOME/.claude"; P="$C/projects/-home-you-site"
mkdir -p "$C/skills/deploy" "$P/memory" "$C/scheduled-tasks/daily" "$HOME/.config/Claude-Work/claude-code-sessions/a/b"
echo "be brief" > "$C/CLAUDE.md"; echo skill > "$C/skills/deploy/SKILL.md"; echo fact > "$P/memory/MEMORY.md"
echo '{"theme":"dark"}' > "$C/settings.json"; echo mine > "$P/11111111-aaaa.jsonl"; echo theirs > "$P/22222222-bbbb.jsonl"; echo task > "$C/scheduled-tasks/daily/SKILL.md"
echo '{"cliSessionId": "11111111-aaaa"}' > "$HOME/.config/Claude-Work/claude-code-sessions/a/b/local_1.json"
echo '{"tasks":[{"file":"/home/you/.claude/scheduled-tasks/daily/SKILL.md"}]}' > "$HOME/.config/Claude-Work/claude-code-sessions/a/b/scheduled-tasks.json"
echo '{"oauthAccount":{"token":"secret"},"mcpServers":{"files":{"command":"npx"}}}' > "$HOME/.claude.json"
says "separate Work" 'Sessions +1 of its own copied' "$TOOL" separate Work
S="$HOME/.claude-work"
check "it has a copy of the setup" test "$(cat "$S/CLAUDE.md" "$S/skills/deploy/SKILL.md" "$S/projects/-home-you-site/memory/MEMORY.md" | tr '\n' ' ')" = "be brief skill fact "
check "it has its own session" test -f "$S/projects/-home-you-site/11111111-aaaa.jsonl"
check "it has its own scheduled task" test -f "$S/scheduled-tasks/daily/SKILL.md"
check "it does not have another account's session" test ! -e "$S/projects/-home-you-site/22222222-bbbb.jsonl"
check "MCP servers were copied" grep -q '"files"' "$S/.claude.json"
refuse "sign-in details were not" grep -q secret "$S/.claude.json"
check "only you can read the folder" test "$(stat -c %a "$S")" = 700
check "the launcher passes the folder" grep -qF "Exec=env \"CLAUDE_CONFIG_DIR=$S\" " "$W"
rm -f "$HOME/.config/Claude-Work/started-with"
check "open the separate account" "$TOOL" open Work
check "it started" wait_for "$HOME/.config/Claude-Work/started-with"
check "Claude got its own Claude Code folder" grep -qxF "$S" "$HOME/.config/Claude-Work/started-with"
refuse "refuse to share an account that is open" "$TOOL" share Work
"$TOOL" quit Work >/dev/null
rm -f "$HOME/.config/Claude-Client A/started-with"
check "open a shared account from a separate one's session" env CLAUDE_CONFIG_DIR="$S" "$TOOL" open "Client A"
check "it started too" wait_for "$HOME/.config/Claude-Client A/started-with"
check "it uses the shared folder" grep -qx shared "$HOME/.config/Claude-Client A/started-with"
"$TOOL" quit --all >/dev/null
check "doctor finds nothing wrong" "$TOOL" doctor
echo newer > "$S/projects/-home-you-site/33333333-cccc.jsonl"
echo '{"cliSessionId": "33333333-cccc"}' > "$HOME/.config/Claude-Work/claude-code-sessions/a/b/local_3.json"
says "share Work again" 'uses ~/.claude again' "$TOOL" share Work
check "a session it had made came along" test -f "$P/33333333-cccc.jsonl"
refuse "the launcher no longer passes a folder" grep -q CLAUDE_CONFIG_DIR "$W"
refuse "the default account cannot be separate" "$TOOL" separate Main

# peers
mkdir -p "$C/sessions"
sleep 60 & peer=$!
printf '{"hostSessionId":"local_1","status":"busy","name":"plan trip"}\n' > "$C/sessions/$peer.json"
echo '{"sessionId":"local_1"}' > "$HOME/.config/Claude-Work/claude-code-sessions/a/b/local_1b.json"
says "peers names the account and the session" '^Work +busy +plan trip$' "$TOOL" peers
kill "$peer"

# doctor, update, bar
cp "$T/bin/claude-desktop" "$T/old-claude"; CLAUDE_APP="$T/old-claude" "$TOOL" add Moved >/dev/null; rm "$T/old-claude"
says "list marks a launcher whose Claude is gone" '^Claude Moved +broken' "$TOOL" list
refuse "doctor finds it" "$TOOL" doctor
check "doctor --fix repairs it" "$TOOL" doctor --fix
check "it opens the Claude found now" grep -qF "Exec=\"$T/bin/claude-desktop\"" "$(entry Moved)"
says "update points to the package manager" 'apt install --only-upgrade claude-desktop' "$TOOL" update
refuse "bar is for macOS" "$TOOL" bar
says "open says when there is no desktop" 'no desktop here' env -u DISPLAY -u WAYLAND_DISPLAY "$TOOL" open Work
check "remove --delete-data" "$TOOL" remove Work --delete-data --yes
check "its folders are gone" test ! -e "$HOME/.config/Claude-Work" -a ! -e "$S"

echo; echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
