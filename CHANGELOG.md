# Changelog

## 0.3.0 (2026-12-31)

- **The Mac app in nine languages.** Claude Multi Desktop Bar, its Settings window and its notifications follow your Mac's language: English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch and Português (Brasil). So do the pages of the Mac installer and the note in the disk image. Account names, the launchers' names ("Claude Work") and the `claude-multi-desktop` command stay as they are. To give this app another language than your Mac's, add it under System Settings → General → Language & Region → Applications.
- **The README and the website's home page in the same languages.** The website opens in your browser's language, and a row at the top switches. The README has a row of languages under its title.
- **Check for Claude Updates works when Claude is not in English.** Claude's menus follow the language Claude runs in, and the app looked for Claude's Check for Updates item under its English name only, so on a Mac set to another language it reported that it could not reach Claude's menu. It now reads the item's name from the installed Claude, for every language Claude comes in.
- **Machine translation, checked by rule.** The translations are made by machine from the English text. A script refuses any that lost a link, a command, a number or a placeholder, so those are the same in every language; the wording itself was read by a person only for 简体中文. Corrections are welcome: [docs/i18n](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/i18n/README.md) says how.

## 0.2.0 (2026-12-28)

- **Windows and Linux.** `add`, `open`, `quit`, `separate`, `share`, `list`, `status`, `peers`, `doctor`, `icon`, `rename` and `remove` now work on Windows 10 and 11 and on Linux. Each account gets its own entry in the Start menu or the applications menu, with its own icon. Windows has its own PowerShell script, `claude-multi-desktop.ps1`; Linux uses the same bash script as macOS. The menu bar app, live usage, usage limits and `update` stay macOS only. [What is different](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux)
- **Tested with the real Claude Desktop** on Ubuntu 22.04 and 24.04 and on Windows Server 2022 and 2025, without signing in. Sessions that message each other and Cowork are not covered by those tests yet.
- **`pipx install claude-multi-desktop` and `uvx`** work on all three systems. Each release also carries the two scripts by themselves.
- **An account named like the start of another** ("Client" and "Client A") is no longer taken for it when both are open.
- **A download for each system,** added to this release on 31 December. `claude-multi-desktop-setup.cmd` for Windows installs the command with a double-click, asks for a name and opens that account. `claude-multi-desktop.deb` installs the command on Ubuntu and Debian. The README and the website have a Download button for each system.

## 0.1.8 (2026-12-28)

- **Keep an account's Claude Code separate.** Every account shares one `~/.claude`, so its sessions, memory and `CLAUDE.md` are visible to the others. Settings → Accounts now has **Keep sessions and setup separate from my other accounts**. It gives that account a Claude Code folder of its own, `~/.claude-NAME`, with a copy of your skills, `CLAUDE.md`, memory, settings and MCP servers, or empty if you prefer. The account's own sessions and scheduled tasks come along. Untick it to share again; sessions made meanwhile are copied back. In Terminal: `separate NAME [--empty]` and `share NAME`. [Details](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **The website, the README and the demo show both.** The demo has a new step that makes the Work account separate, and the manual has pictures of it.
- **`peers` labels sessions started in a terminal correctly.** It used to show their name in the wrong column and call them unnamed.

## 0.1.7 (2026-12-25)

- **See when Claude Code needs a new sign-in.** claude.ai gives Claude Code its long-lived token only while an account's sign-in is recent, and at times wants you to approve Claude first. Until then Claude keeps asking you to sign in, and it gives the reason only in its log. The menu bar app now reads that log. The menu bar shows a red !, the account's line turns red, and the first menu item is **Sign In Again to Claude NAME for Claude Code…** or **Approve Claude in Claude NAME…**. You get one notification for each change. After you sign in again, the app opens a new Code session in that window, so that an approval comes up while you are there; this needs Accessibility access. Closed accounts wait until you open them, and Settings → General turns this off. [Details](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#when-claude-code-asks-you-to-sign-in-again)
- **Signing in, corrected.** Claude's sign-in email holds a link, not a code, but the guide, the manual, the website, Settings and the command all said to type the code Claude emails you. Open the link on your phone, pasted into the browser's address bar, and type the code that page shows into the account's window. A link clicked on the Mac can land in another account's window, as a Google sign-in can.
- **An account that Claude closed for an update opens again.** Claude installs a downloaded update by closing an account that has sat idle. With another account open the update cannot go in, so that account stayed closed. The menu bar app now notices when an account closes by itself, installs the update for every account and reopens them all, that one too. Settings → General has a checkbox for it, on at first.
- **Download for Mac** on the website downloads the disk image directly.

## 0.1.6 (2026-12-17)

- **Put the accounts in your order.** Drag an account up or down in Settings → Accounts, or right-click it for **Move Up** and **Move Down**. The menu, the menu bar and ⌘1 to ⌘9 follow the order.
- **The menu no longer jumps while open.** Opening the menu starts a refresh; when its answer came back, the open menu was rebuilt under the pointer and grew or jumped. Now only its titles change while it is open, and anything else waits until it closes.
- **A new icon shows at once.** Settings showed the old icon style for about two seconds after you picked another: it waited for a full refresh, which also lists the Claude Code sessions. The choice now shows at once, and every refresh shows the accounts before it lists the sessions.
- **A smaller Settings window.** It opens at 680 points wide instead of 760, and the Accounts pane at 520 high instead of 640: the Open and Quit buttons sit under the account's name, and an account with more to show scrolls.
- **A manual.** [How to use claude-multi-desktop](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) goes from the install to adding an account, logging in, switching accounts, reading usage, handing work between sessions, usage limits, updates, removing an account and fixing common problems, one task at a time, with pictures. The website carries the same manual.
- **A website that is easier to find your way around.** Every page has the same menu (Manual, Install, FAQ, Changelog, GitHub) and footer, and the home page shows what the app does with pictures of it.
- **A slower demo.** The demo now stops on each step long enough to read it, and runs about a minute.

## 0.1.5 (2026-12-17)

- **The menu bar app is the app.** The installer and the disk image now carry only Claude Multi Desktop Bar; the small window app "Claude Multi Desktop" is gone, because the menu bar app does everything it did. The installer removes the old app, starts the menu bar app and, the first time, opens its Settings window. With the command installed from Homebrew or PyPI, `claude-multi-desktop bar --install` downloads the same app from the release into `~/Applications` (no Gatekeeper prompt), and `claude-multi-desktop bar` opens it. `add` mentions `bar --install` while the menu bar app is not installed.
- **Settings window.** **Settings…** (⌘,) in the menu, or ⌥ on an account for **Edit Claude NAME…**, opens a window that lists every account with its icon, state, sign-in and usage. Rename an account, change its icon style (letter, Claude icon with a badge, or a picture) and colour, open or quit it, show its folder, or remove it, with or without its sign-in and chats. An account whose launcher was removed can get one again, and a launcher made by hand can be swapped for an editable one. The General pane holds what the menu bar shows, live usage, opening at login, the Claude update and the launcher check, which moved there from the menu.
- **Usage limits per account.** In Settings → Accounts, each account can warn you when it reaches a share of its 5-hour or weekly limit you choose (50% to 95%), and can have a hard limit (75% to 100%) that also pauses its Claude Code sessions, so they send no more requests, until you resume them from the window or the menu, or, if you tick it, until the limit resets. Both are off until you turn them on. The menu bar shows ⏸ while sessions are paused, and the app resumes them when it quits. Live usage is asked for every minute while an account is near a limit.
- **The menu bar app updates itself.** Once a day it asks GitHub for the latest release and offers it with its release notes: **Install Update**, **Remind Me Later** or **Skip This Version**. An update is checked against the SHA-256 checksum GitHub lists and against the app's identity, version and signature before it replaces the running copy, which then opens again. Settings → General turns the check off, or lets updates download and install by themselves when the app quits. The installer now gives the app to the person at the screen, so later updates need no password.
- **The keychain asks once, not after every update.** Live usage now reads the sign-ins in a small helper inside the app, *Claude Multi Desktop Bar Usage*, which hands the app only the percentages and runs with the hardened runtime. macOS remembers the program allowed to read "Claude Safe Storage" by a hash of its code; the app changed with every release, so it asked for your password again after each one, while the helper stays the same from release to release (its built copy is kept in the repository). You are asked once more, for the helper, and then not again after updates.
- **Copy a session's name from the menu bar.** A Claude Code session's name, its title in the sidebar, is its address. **Claude Code Sessions** in the menu bar lists the running sessions of every account, grouped by account; click one to copy its name and paste it into a session in another account, or ⌥-click to copy a request to take over its work ("Take over from blog redesign: ask it where it stopped, tell it to stop, then continue."). Two sessions with the same name are pointed out.
- **Guide: [a session's name is its address](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address).** How to hand work over or take it over by name, what happens with two sessions of one name or after a rename, and why the old session stops. The `handoff` skill of the Claude Code plugin does the take-over the same way.
- **The menu bar item stays in view.** It now starts at the right end of the menu bar, next to the clock, and remembers where you ⌘-drag it. Before, it started at the far left, which is where macOS hides items first when the menu bar is full, so on a busy menu bar it seemed to have quit.
- **Log in with your email.** Add Account…, Settings and the guide now say to log in with the account's email address and the code Claude emails you, not Continue with Google, whose browser sign-in can land in another account's window; you log in once. Add Account… also asks for the icon style.
- **Remove an account signed in by mistake.** `remove NAME --delete-data` now also deletes the folder of an account whose launcher was removed earlier, and nothing is removed when it refuses (for an open account or your first account).
- **A shortcut that opens the menu from any app**, recorded in Settings → General.
- **About and General do more.** About lists what the app does and has **Check for Updates…** and **Copy Diagnostic Info** (versions and counts, no names or sign-ins); **Report a Problem** copies it first. General has **Restore Defaults…** and **Uninstall…**.
- **`peers --tsv`**, one record per running session with its account folder, for scripts and the menu bar; the last field is the session's process id. `peers` now says that a session's name is its address.
- **Shorter README.** The README keeps the quick start, what is different, what you can do, other tools and the FAQ; the rest moved word for word to the [full guide](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md).
- **npm is no longer published.** The npm package stays at 0.1.2. If you installed with npm, run `npm uninstall -g claude-multi-desktop` and install with Homebrew, the installer, the disk image or PyPI. Each release is still on GitHub Packages as `@jackson-cmd/claude-multi-desktop`.

## 0.1.4 (2026-12-16)

- **Menu bar item.** Claude Multi Desktop Bar shows each open account's usage in the menu bar (live from claude.ai once you turn on Live Usage and allow the keychain prompt, otherwise as Claude last recorded it), asks a running Claude to check for updates (needs Accessibility access), adds an account and opens it to log in (and says which accounts are not logged in), switches between accounts (click one, or ⌘1 to ⌘9), installs a downloaded Claude update in one click, quits one account or all of them, opens all of them, and can open at login. It is in the installer and the disk image; `packaging/menubar/build.sh` builds it from a clone.
- **`update`.** Claude installs a downloaded update only when no Claude window is open, which never happens while several accounts are open. `update` checks the download's signature, quits every account, installs it and reopens the accounts that were open. `update --check` only reports.
- **`status`.** Claude's version, a downloaded update, and for each account whether it is open and the 5-hour and weekly usage Claude Desktop last recorded for it, with the time it was recorded. `--tsv` gives the same for scripts.
- `quit --all`, `status` and `update` also cover accounts opened by a launcher made by hand (any `Claude-NAME` folder), and name them after that launcher.

## 0.1.3 (2026-11-27)

- **`quit NAME` and `quit --all`.** Quit Claude in one account, several, or every account (including one opened the normal way), as ⌘Q does, and wait until each window has closed. If a window does not close, for example because it is asking about unsaved work, the command says so and exits with an error. `quit --all` is the first step of [Updating Claude Desktop](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#updating-claude-desktop).
- **`doctor` and `doctor --fix`.** Checks every launcher: that the Claude.app it opens is still there, that it can run, that no two launchers open the same account (as happens when a launcher is duplicated in Finder), and that it has an icon. It also lists account folders whose launcher was removed, with the `add` command that brings them back. `--fix` points launchers at the Claude.app found now (after Claude.app was moved or reinstalled elsewhere), makes them runnable and redraws lost icons; it never touches sign-ins or chats.
- **`list` shows broken launchers.** A launcher whose Claude.app is gone shows as `broken`, with a hint to run `doctor --fix`.
- **Claude Multi Desktop app.** New choices: quit an account, quit every account before updating Claude, and check and repair launchers.
- **GitHub Packages.** Each release's npm package is also published to GitHub Packages as `@jackson-cmd/claude-multi-desktop`, so it shows under Packages on the repository page.
- An account counts as open only when Claude's main process runs with its folder; Claude opened the normal way counts for the default account only when it is the Claude.app this tool finds.

## 0.1.2 (2026-11-15)

- **Clear steps when macOS blocks the app.** The disk image now has a text file next to the app, "If macOS blocks the app.txt", with the steps to allow the unsigned app or installer on macOS 15 and later (Privacy & Security → Open Anyway) and on macOS 14 and earlier (right-click → Open). The README has the same steps.
- **npm.** `npx claude-multi-desktop add Work` or `npm install -g claude-multi-desktop`. The README and the website list only the install methods that work: Homebrew, the installer, the disk image, npm, the Claude Code plugin, curl and git.

## 0.1.1 (2026-11-15)

- **More ways to install.** Homebrew (`brew install jackson-cmd/tap/claude-multi-desktop`), a Mac installer (`.pkg`), a disk image (`.dmg`) and a Claude Code plugin marketplace, plus npm and PyPI packaging.
- **Claude Multi Desktop app.** The installer and the disk image carry a small double-click app that adds, opens, renames and removes accounts through dialogs, so you never need Terminal.
- **Custom icons.** `add NAME --icon claude` gives the launcher your own Claude icon with a coloured letter badge, drawn on your Mac from the Claude.app you have (nothing from Anthropic is shipped). `--icon /path/to/picture` uses any picture. `icon NAME` changes the icon or colour of an existing launcher.
- **Rename.** `rename NAME NEW` gives a launcher a new name and keeps its sign-in and chats.
- **account-handoff plugin for Claude Code.** One skill that hands a task to a Claude Code session in another account and relays the reply. It refuses to move work to another account because one account has reached a usage limit.
- `list --names` prints bare launcher names for scripts.

## 0.1.0 (2026-11-15)

First release: `add`, `add --default`, `list`, `open`, `peers` and `remove`, in one bash script with no dependencies.
