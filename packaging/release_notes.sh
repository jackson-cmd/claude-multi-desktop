#!/usr/bin/env bash
# Print the release notes of VERSION: its CHANGELOG.md section followed by the ways to install.
set -euo pipefail
cd "$(dirname "$0")/.."
v="$1"
awk -v v="$v" '/^## / { on = (index($0, "## " v " ") == 1 || $0 == "## " v) ; next } on' CHANGELOG.md | sed '/./,$!d'
cat <<NOTES

### Install

**macOS**

\`\`\`bash
brew install jackson-cmd/tap/claude-multi-desktop
claude-multi-desktop bar --install    # adds the menu bar app to ~/Applications
\`\`\`

- **Mac installer:** \`claude-multi-desktop-$v.pkg\` below installs the menu bar app Claude Multi Desktop Bar and the command, and starts the app.
- **Disk image:** \`claude-multi-desktop-$v.dmg\` below; drag Claude Multi Desktop Bar to Applications and double-click it.

**Windows 10 and 11**

- **Setup file:** \`claude-multi-desktop-setup.cmd\` below; double-click it. It installs the command, asks for a name such as Work, puts Claude Work in the Start menu and opens it. If Windows shows *Windows protected your PC*, click **More info**, then **Run anyway**.

Or in PowerShell; then open a new terminal:

\`\`\`powershell
irm https://github.com/jackson-cmd/claude-multi-desktop/releases/download/v$v/claude-multi-desktop.ps1 -OutFile "\$env:TEMP\\claude-multi-desktop.ps1"
powershell -ExecutionPolicy Bypass -File "\$env:TEMP\\claude-multi-desktop.ps1" install
\`\`\`

**Linux**, with Claude Desktop from [Anthropic's package](https://code.claude.com/docs/en/desktop-linux)

- **Debian package**, for Ubuntu and Debian: \`claude-multi-desktop_${v}_all.deb\` below; open it, or run \`sudo apt install ./claude-multi-desktop_${v}_all.deb\`.

On any Linux:

\`\`\`bash
mkdir -p ~/.local/bin
curl -fsSL https://github.com/jackson-cmd/claude-multi-desktop/releases/download/v$v/claude-multi-desktop -o ~/.local/bin/claude-multi-desktop
chmod +x ~/.local/bin/claude-multi-desktop
\`\`\`

**Any system**

- **PyPI:** \`uvx claude-multi-desktop add Work\` or \`pipx install claude-multi-desktop\`
- **Claude Code plugin:** \`/plugin marketplace add jackson-cmd/claude-multi-desktop\`, then \`/plugin install account-handoff@multi-desktop\`

### If macOS blocks the app or installer

If macOS says *"Apple could not verify 'Claude Multi Desktop Bar' is free of malware"*: the app and the installer are not signed with an Apple Developer ID, so macOS blocks each of them the first time you open it. The code is open source, and you only need to allow it once.

**macOS 15 (Sequoia) and later**

1. Double-click the app (or the \`.pkg\`) once. When macOS blocks it, click **Done**.
2. Open **System Settings → Privacy & Security** and scroll down to the **Security** section. You will see *"'Claude Multi Desktop Bar' was blocked to protect your Mac."* (for the installer, its file name). Click **Open Anyway**.
3. Enter your Mac login password (or use Touch ID). If macOS asks once more, click **Open Anyway** again. From then on it opens normally.

**macOS 14 (Sonoma) and earlier**

1. Right-click (or Control-click) the app (or the \`.pkg\`) and choose **Open**.
2. Click **Open** in the dialog. You only do this once.

Want no warning at all? Install with Homebrew instead: \`brew install jackson-cmd/tap/claude-multi-desktop\`, then \`claude-multi-desktop bar --install\`.

Unofficial; not affiliated with Anthropic. For legitimate use only, with accounts you are entitled to use. Do not use it to get around usage limits or to share accounts.
NOTES
