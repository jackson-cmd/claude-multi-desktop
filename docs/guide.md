# claude-multi-desktop: the full guide

The [README](../README.md) has the short version: quick start, what is different, other tools and the FAQ. The [manual](manual.md) walks through everyday use step by step, with pictures. This page has everything else. Where it does not name a system, it describes macOS; [Windows and Linux](#windows-and-linux) lists what is different there.

**On this page:** [What it does](#what-it-does) · [Menu bar](#menu-bar) · [Sessions across accounts](#sessions-talk-across-accounts) · [What is shared](#what-is-shared-and-what-is-not) · [Keep an account separate](#keep-an-account-separate) · [Windows and Linux](#windows-and-linux) · [Commands](#commands) · [Install](#install) · [Sign-in and updates](#sign-in-and-updates) · [Icons and names](#icons-and-names) · [How it works](#how-it-works) · [Who it is for](#who-it-is-for)

## What it does

Most other tools decide for you what accounts share. Here the sign-ins are always separate, and you choose for each account whether its Claude Code is shared or [separate](#keep-an-account-separate).

| Problem | Without it | With claude-multi-desktop |
|---|---|---|
| Only one account at a time | Opening Claude again brings the same window back, so you sign out and in to switch accounts | Each account gets its own launcher and window, and all of them stay signed in |
| Setup copied by hand | Skills, `CLAUDE.md`, memory and MCP servers set up in one account are missing in the other | Every account reads the same `~/.claude`, so you set things up once ([what is shared](#what-is-shared-and-what-is-not)) |
| Work data in every account | Memory and `CLAUDE.md` either mix, or you set each account up by hand | One checkbox gives an account its own Claude Code, from a copy of your setup ([how](#keep-an-account-separate)) |
| Copy and paste between accounts | A session in one account cannot reach a session in another | Sessions see each other and message across accounts ([how](#sessions-talk-across-accounts)) |
| Claude does not update | Claude downloads an update, but its installer gives up ("App Still Running") while another account's window is open | `claude-multi-desktop update`, or one click in the [menu bar](#menu-bar), quits every account, installs the update and reopens the accounts |
| Usage you cannot see | Each account's limits are in its own settings window, and the figures Claude saves on disk can be a day old | The menu bar shows every account's 5-hour and weekly usage, live, with reset times |
| Login lands in the wrong window | A sign-in finished on this Mac (the emailed link, or Google) goes to one of the open Claude windows, which may be another account's | Open the emailed link on your phone and type the code it shows into the right window ([signing in](#signing-in)) |
| Which window is which | Every window looks like the same Claude | Each launcher gets its own name, colour and icon ([icons and names](#icons-and-names)), and `status` lists every account and whether it is open |

It is one bash script you can read in five minutes. Each launcher opens the Claude.app you already have with Electron's public `--user-data-dir` flag: it makes no copy of Claude.app, re-signs nothing and runs nothing in the background, and Claude's own updates reach every account ([how it works](#how-it-works)).

## Menu bar

**Claude Multi Desktop Bar** is the app: a small item in the menu bar, such as `W 42% · P 61%`, and a Settings window. It is free and open source under the same MIT license, with no license key, trial or account. The installer puts it in `/Applications` and starts it; from the disk image you drag it there. If you installed the command with Homebrew, PyPI or curl, `claude-multi-desktop bar --install` downloads the same app from the release into `~/Applications` and opens it. You can also build it from a clone with `packaging/menubar/build.sh ~/Applications` (needs Xcode or the Command Line Tools).

- **Usage at a glance.** Each open account's weekly or 5-hour usage. With live usage on (Settings → General), the figures are current, show when each limit resets and cost none of your usage; otherwise they are what Claude Desktop last recorded, dimmed when older than three hours.
- **Switch accounts.** Click an account (or press ⌘1 to ⌘9) to bring its window forward or open it. Accounts from launchers you made by hand show up too.
- **Add an account.** **Add Account…** (⌘N) asks for a name and an icon style, makes the launcher, opens the window and notices when you have logged in.
- **Usage limits.** Per account, a warning when it reaches a share of its 5-hour or weekly limit you choose, or a hard limit that also pauses its Claude Code sessions until you resume them ([usage limits](#usage-limits)). Off until you turn them on.
- **A shortcut from any app.** Record one in Settings → General, such as ⌃⌥C, and it opens this menu wherever you are.
- **Settings…** (⌘,) opens the [Settings window](#settings-window), where accounts are renamed, given another icon or colour, put in the order you want, and removed. Hold ⌥ in the menu and each account turns into **Edit Claude NAME…**, which opens Settings on that account. Opening the app again from Finder or Spotlight opens Settings too.
- **Update in one click.** When Claude has downloaded an update, an arrow appears and the first menu item installs it for every account, as `update` does. **Check for Claude Updates** asks a running Claude to check.
- **Claude Code sign-ins.** When claude.ai stops giving an account's Claude Code its token, the item shows a red **!** and the menu offers to sign that account in again or to approve Claude ([details](#when-claude-code-asks-you-to-sign-in-again)).
- **Copy a session's name.** **Claude Code Sessions** lists the running sessions of every account; click one to copy its name and paste it into a session in another account, or ⌥-click to copy a request to take over its work ([how names work](#a-sessions-name-is-its-address)).
- **Quit** one account or all of them, **Open All Accounts**.
- **Updates itself.** Once a day it asks GitHub whether there is a newer version, shows what is new and installs it when you click **Install Update**: **Skip This Version** and **Remind Me Later** are there too, and Settings → General can turn the check off or let updates install by themselves ([details](#updating-claude-multi-desktop)).
- **Stays in view.** The item starts at the right end of the menu bar, next to the clock. When the menu bar is full, macOS hides the items furthest left first, so other items go before this one. ⌘-drag it elsewhere and it stays there.

### Languages

The app, its Settings window and its notifications follow your Mac's language: English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch and Português (Brasil). Any other language shows English. The Mac installer's pages and the note in the disk image come in the same languages.

To give this app another language than your Mac's, open System Settings → General → Language & Region → Applications, add Claude Multi Desktop Bar and pick the language. Account names, the launchers' names (such as Claude Work) and the `claude-multi-desktop` command are the same in every language. Claude's own windows and menus follow the language Claude is set to, which this app does not change. The command's messages in Terminal are in English.

The translations are made by machine and checked by rule for commands, links and numbers. If a sentence reads wrong in your language, [docs/i18n](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/i18n/README.md) says how to correct it.

### Settings window

**Settings…** in the menu (⌘,) opens a window with three panes.

- **Accounts** lists every account with its icon, whether it is open and signed in, and its usage. Drag an account up or down (or right-click it for **Move Up** and **Move Down**) to change its place in the menu, in the menu bar and for ⌘1 to ⌘9. Select one to:
  - **Open** it or bring it to the front, or **Quit** it.
  - **Rename** it: the launcher becomes `Claude NEW`; its sign-in and chats stay, as with `rename`.
  - Change its **icon**: a coloured letter, your Claude icon with a letter badge, or any picture, in one of eight colours or any colour you pick, as with `icon`.
  - Set its [usage limits](#usage-limits).
  - See where its sign-in and chats are kept, and **Show in Finder**.
  - **Remove Account…**: the launcher goes, and with *Also delete its sign-in and chats on this Mac* ticked its folder goes too. An open account quits first. Left unticked, the account stays in the list without a launcher, and **Make a Launcher…** brings it back. Claude Code sessions are never deleted, because every account shares `~/.claude`.

  An account that has not signed in yet says how to log in ([with your email](#signing-in)). A launcher you made by hand can be swapped for one made here with **Replace with an Editable Launcher…** (the old one goes to the Trash), so its name and icon can be changed. **+** adds an account, or a launcher for the account you already use; **−** removes the selected one.
- **General**: what the menu bar shows, a keyboard shortcut that opens the menu from any app, live usage from claude.ai, opening at login, updates of this app (check daily, install by themselves, **Check Now**), Claude's version with **Check for Claude Updates**, **Check and Repair** for the launchers (as `doctor --fix`), **Restore Defaults…** and **Uninstall…** (the app goes to the Trash with its settings and login item; accounts, launchers and the command stay).
- **About**: what the app does, the version, **Check for Updates…**, **Copy Diagnostic Info** (versions and counts, no names or sign-ins, for a bug report), the guide, the code and **Report a Problem**, which copies the diagnostic info first.

### Usage limits

Each account can have two limits, set in Settings → Accounts under **Usage limits**. Both are off until you turn them on.

- **Warn me at** 50% to 95% of its 5-hour or weekly limit: when the account reaches that share, a window says so and when the limit resets. It shows once each time the share is passed, not again every few minutes.
- **Hard limit at** 75% to 100%: the window shows, and the account's Claude Code sessions are paused so that they send no more requests. A command a session already started finishes first, and a session that starts while the account is still over the limit is paused too. Choose **Resume Now** in the window or **Resume Claude NAME's Paused Sessions** at the top of the menu to let them carry on; they then run until usage drops below the limit and passes it again. Tick *Resume them when usage is below the limit again* to have them carry on by themselves once the limit resets.

The menu bar shows ⏸ while sessions are paused, and the account's line in the menu says how many. Pausing stops the session's process (as Ctrl-Z does in Terminal) and resuming continues it; only Claude Code processes of that account are paused, never Claude Desktop itself or its chats. When the menu bar app quits, it resumes every session it paused.

Limits go by the usage the menu shows. With [live usage](#permissions-macos-asks-for) on, it is checked every five minutes, and every minute while an account is within ten points of a limit; without it, the figures are what Claude last recorded, which can be hours old, so turn live usage on for limits you rely on.

### Permissions macOS asks for

A few features ask macOS for permission the first time you use them: live usage asks for keychain access, Check for Claude Updates and the Code session opened after a new sign-in ask for Accessibility, and the [Claude Code sign-in](#when-claude-code-asks-you-to-sign-in-again) alerts ask to send notifications. Everything else works without them. Without live usage the item reads files on your Mac and runs the `claude-multi-desktop` script inside it; it never signs in anywhere, and its only request is the daily update check, which asks GitHub for the latest release and sends nothing about you or your accounts (turn it off in Settings → General). `claude-multi-desktop status` prints the recorded figures in Terminal.

<details>
<summary>What each permission is for, and how to take it back</summary>

| Feature | What macOS shows | What to do | Why |
|---|---|---|---|
| **Live usage from claude.ai** (off until you turn it on in Settings → General) | *Claude Multi Desktop Bar Usage wants to use your confidential information stored in "Claude Safe Storage" in your keychain.* | Type your Mac login password and click **Always Allow** (**Allow** asks again next time; **Deny** keeps the recorded figures) | Claude Desktop keeps each account's sign-in in that account's folder, encrypted with the key it stores in your keychain under that name. A small helper inside the app, *Claude Multi Desktop Bar Usage*, reads the sign-in with that key and asks claude.ai for that account's usage, the same request Claude's usage settings make, every five minutes and when you open the menu (at most once a minute). It hands the app only the percentages; the sign-in stays in the helper's memory and is sent only to `https://claude.ai`. macOS remembers the allowed helper by a hash of its code, and every release carries the same helper, so updates of the app do not ask again. |
| **Check for Claude Updates** | *"Claude Multi Desktop Bar" would like to control this computer using accessibility features.* | Open System Settings → Privacy & Security → Accessibility, turn on **Claude Multi Desktop Bar**, then choose the item again | It presses Claude's own **Check for Updates…** menu item in a running Claude window for you. After you sign an account in again, it presses **Go → Code** and **File → New Session** in that account's window. |
| **Claude Code sign-in alerts** | *"Claude Multi Desktop Bar" would like to send you notifications.* | Click **Allow** | It tells you once when Claude Code in an account needs a new sign-in or an approval, and when that is done. Without it the menu bar item still turns red. |

The keychain question comes back only when a release changes the helper itself, which the changelog says. Accessibility is granted to the app, so it comes back once after each update of the app, and after every build if you build it yourself. To take a permission back: Keychain Access → login → "Claude Safe Storage" → Access Control for the first, and the Accessibility list for the second.

</details>

## Sessions talk across accounts

Every account that is not [kept separate](#keep-an-account-separate) records its running Claude Code sessions in the same place, so a session in one account can see the sessions in another and send one a message with Claude Code's built-in `ListAgents` and `SendMessage` tools. This works in the **Code** tab of Claude Desktop (tested with Claude Code 2.1).

### A session's name is its address

A session is addressed by its name, the title shown in the Claude Desktop sidebar. Rename a session there to give it a short name. To hand work over, copy the name of the other session and give it to a session in this account in plain words:

- *"Take over from blog redesign: ask it where it stopped, tell it to stop, then continue."* Claude asks the other session for its progress with `SendMessage`, gets the answer and carries on from there.
- *"Send release notes the plan above and ask it to start on section 2."*
- *"List the other Claude sessions running on this Mac."* Claude calls `ListAgents` and shows sessions from every account.

To copy a name, open **Claude Code Sessions** in the [menu bar](#menu-bar) and click the session; ⌥-click copies the whole take-over request. In Terminal, `peers` prints the same list with the account of each session:

```text
$ claude-multi-desktop peers
ACCOUNT        STATUS SESSION
Personal       idle   side project
Work           busy   blog redesign
Work           idle   release notes
```

- **The other session has to be running** in its account's window. Only running sessions are listed.
- **Replies come back by themselves.** A message carries the name of the session that sent it, so the other session knows whom to answer, and the answer arrives in your session as a new message. There is nothing to check or refresh.
- **Two sessions with one name.** `ListAgents` then shows a short code after each name, such as `release notes [3f9a21]`. Give the name with its code, or rename one of the two; the menu bar points such names out.
- **After a rename,** use the new name.
- **One writer at a time.** The take-over request asks the old session to stop, so two sessions never edit the same files.

A side project started in the wrong account's window moves to the right account this way, and a plan drafted in your personal account can go to a session in your work account, with the shared skills and `CLAUDE.md` on both sides. The [Claude Code plugin](#install) packages the hand-over as a skill.

`peers` and the **Claude Code Sessions** menu read Claude Code's local session list, so a future Claude release may change what they can show.

## What is shared and what is not

This is the default. An account you [keep separate](#keep-an-account-separate) has its own version of everything in the right-hand column.

| | Separate in each account | Shared by every account |
|---|:---:|:---:|
| Sign-in, plan, chats and projects | ✓ | |
| Desktop settings, connectors, extensions, `claude_desktop_config.json` | ✓ | |
| Claude Code skills, commands, agents, hooks, `settings.json` | | ✓ |
| `CLAUDE.md` and Claude Code memory | | ✓ |
| Claude Code MCP servers | | ✓ |
| List of running Claude Code sessions (what makes messaging work) | | ✓ |

Claude Desktop keeps each account in its own folder under `~/Library/Application Support/` (`Claude` for your first account, `Claude-Work`, `Claude-Personal`, …). Claude Code keeps its setup in `~/.claude` (and `~/.claude.json`), and the launchers leave both alone, so every account uses the same ones.

**Shared means shared.** Memory or `CLAUDE.md` text written in one account is visible to the others. If work data must stay inside the work account, keep that account separate.

### Keep an account separate

Open **Settings → Accounts**, select the account and tick **Keep sessions and setup separate from my other accounts**. If the account is open, it quits and opens again, which stops its running Claude Code sessions. In Terminal, quit the account and run `claude-multi-desktop separate Work`.

Everything in the right-hand column of the table above is then the account's own, in `~/.claude-work`:

- **Setup.** It starts with a copy of your skills, commands, agents, hooks, plugins, `CLAUDE.md`, memory, `settings.json` and the MCP servers you added for every project. Untick the copy, or add `--empty`, to start with nothing. After that, a change in one place does not reach the other.
- **Sessions.** The account's own sessions and scheduled tasks are copied, so they open as before. The originals stay in `~/.claude`; delete them there if other accounts must not be able to read them.
- **Messages.** Its sessions and those of other accounts no longer appear in each other's `ListAgents` and cannot message each other, so work cannot be handed across.

Untick the box, or run `share Work`, to go back. The account's sessions are copied to `~/.claude`; its own skills, memory and settings stay in `~/.claude-work`, unused, and come back if you separate it again.

Good to know:

- The account Claude opens the normal way always uses `~/.claude`. Keep the other accounts separate instead.
- The launcher passes the folder on with Claude Code's `CLAUDE_CONFIG_DIR` setting. A launcher made by hand for the same account does not, and opens it with the shared folder; `doctor` points such a launcher out.
- A hook or status line in `settings.json` that names a script in `~/.claude` keeps running that script.
- `claude` in Terminal uses `~/.claude`. For the account's own, run `CLAUDE_CONFIG_DIR=~/.claude-work claude`; it asks you to log in once.
- It keeps the accounts' data apart, but it is no security boundary: everything still belongs to your Mac user, so a session you ask to look can still read the other folder, or find the other account's sessions in the Mac's process list. To rule that out, use a second macOS user.

## Windows and Linux

The commands, the choice between shared and separate, and the sign-in are the same as on a Mac. These things differ:

| | macOS | Windows | Linux |
|---|---|---|---|
| Your accounts appear in | `~/Applications` | the Start menu | the applications menu |
| An account's sign-in and chats | `~/Library/Application Support/Claude-NAME` | `%LOCALAPPDATA%\Claude-Data\Claude-NAME` (Windows 11) | `~/.config/Claude-NAME` |
| A separate account's Claude Code | `~/.claude-NAME` | `%USERPROFILE%\.claude-NAME` | `~/.claude-NAME` |
| Icon | letter, your Claude icon or a picture | letter or a picture | letter, your Claude icon or a picture |
| Updating Claude | `update`, or one click | Claude updates itself; if it does not, run `quit --all` first | your package manager, then open the accounts again |
| Menu bar app, live usage, usage limits | yes | no | no |

**What you need.** Windows 10 (version 2004) or 11 with Claude Desktop from [claude.ai/download](https://claude.ai/download). On Linux, [Claude Desktop from Anthropic's package](https://code.claude.com/docs/en/desktop-linux) and `python3`, which Ubuntu and Debian desktops come with.

Good to know:

- **Signing in** works as [described below](#signing-in): type the code from your phone. A link clicked on the computer goes to the account Claude opens the normal way.
- **Open windows look alike.** They all show the normal Claude icon, and the taskbar or dock can group them under one icon.
- **Closing a window does not quit that account on Windows.** Claude stays in the notification area. `claude-multi-desktop quit NAME` ends it.
- **On Windows 10, uninstalling Claude deletes every account's sign-in and chats.** Windows 10 keeps them inside Claude's app package, under `%LOCALAPPDATA%\Packages`; `list` shows where. On Windows 11 they stay in `Claude-Data`.
- **On Windows, add accounts from your own terminal,** not from a Claude Code session in Claude Desktop. Windows would hide the new shortcut from the Start menu, so the command stops and says so.

### What has been tested

On a Mac, it is used every day with two signed-in accounts, and the tests run on macOS.

Every change to the Windows and Linux scripts is tested with the real Claude Desktop on Ubuntu 22.04 and 24.04, and on Windows Server 2022 and 2025, the closest that GitHub offers to Windows 10 and 11. The test opens three accounts at once, one of them separate, checks that each has its own data, then quits and removes them. It never signs in.

Signing in was tested by hand with version 0.2.0, in December 2026:

- **Ubuntu 24.04:** two accounts were signed in at the same time. Both sign-ins were still there after quitting one account, quitting all of them, opening them again from the applications menu, and reinstalling the Claude Desktop package.
- **Windows 11, in a virtual machine:** two accounts were signed in at the same time, each in its own window.

Not covered on Windows and Linux yet: sessions that message each other across accounts, Cowork in an added account, and signing in on Windows 10. If something does not work, please [open an issue](https://github.com/jackson-cmd/claude-multi-desktop/issues).

## Commands

| Command | What it does |
|---|---|
| `add NAME` | Make the launcher `Claude NAME` with its own sign-in (folder `Claude-NAME`) |
| `add NAME --default` | Make a launcher for the account you already use |
| `open NAME` | Open that account's window |
| `list` | Show your launchers, their folders and which ones are open |
| `status` | Claude's version, a downloaded update, and each account's state and recorded usage (`--tsv` for scripts) |
| `update` | Install the Claude update Claude has downloaded: quit every account, install it, reopen them (`--check` only reports; `--yes` skips the question) |
| `quit --all` | Quit Claude in every account, including one opened the normal way or by a launcher made by hand |
| `separate NAME` | Give that account its own Claude Code sessions and setup ([details](#keep-an-account-separate); `--empty` starts without a copy of yours) |
| `share NAME` | Let it use the shared `~/.claude` again |
| `peers` | Show the Claude Code sessions running in every account; a session's name is its address (`--tsv` for scripts) |
| `remove NAME` | Delete the launcher and keep the account's sign-in and chats |
| `bar` | Open the menu bar app (`--install` downloads it to `~/Applications`, or updates it) |

<details>
<summary>All other commands and options</summary>

| Command | What it does |
|---|---|
| `add NAME --color HEX` | Choose the icon colour, e.g. `--color 7A5AE0` |
| `add NAME --icon claude` | Use your own Claude icon with a coloured letter badge, drawn on your Mac |
| `add NAME --icon /path/to/picture` | Use any PNG, JPEG, HEIC or ICNS picture as the icon |
| `icon NAME --icon … --color HEX` | Change the icon or colour of an existing launcher |
| `rename NAME NEW` | Rename a launcher and keep its sign-in and chats (the account folder keeps its name) |
| `list --names` | Print the launcher names only, one per line |
| `quit NAME` | Quit Claude in that account, as ⌘Q does (several names work too) |
| `doctor` | Check every launcher, and list account folders whose launcher was removed |
| `doctor --fix` | Also repair launchers: point them at Claude.app after it moved, make them runnable, redraw lost icons |
| `remove NAME --delete-data` | Also delete that account's folder, and its own Claude Code folder if it has one (asks you to type the name; never touches your first account). Works too for an account whose launcher was removed earlier |

Launchers go to `~/Applications`; set `CMD_APPS_DIR` to put them elsewhere. If Claude.app is not in `/Applications` or `~/Applications`, set `CLAUDE_APP=/path/to/Claude.app`.

</details>

## Install

| Method | How |
|---|---|
| **Homebrew** (shortest) | `brew install jackson-cmd/tap/claude-multi-desktop`, then `claude-multi-desktop bar --install` for the [menu bar app](#menu-bar) |
| **Disk image (.dmg)** | [Download the disk image](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg), open it, drag **Claude Multi Desktop Bar** to Applications and double-click it there. You never need Terminal: its menu and Settings window add, open, quit, rename, restyle and remove accounts, install a Claude update and repair launchers. |
| **Mac installer (.pkg)** | [Download the installer](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.pkg) and open it. It installs the [menu bar app](#menu-bar) **Claude Multi Desktop Bar** to `/Applications`, starts it, and installs the command to `/usr/local/bin`. |
| **PyPI** | `uvx claude-multi-desktop add Work` runs it without installing; `pipx install claude-multi-desktop` (or `uv tool install`) installs the command; `claude-multi-desktop bar --install` adds the menu bar app on a Mac. `uvx` and `pipx` work on Windows and Linux too. |
| **Windows setup file** | [Download the setup file](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop-setup.cmd) and double-click it. It installs the command, asks for a name, puts **Claude NAME** in the Start menu and opens it. Or in PowerShell, the two lines [below](#windows). |
| **Debian package (.deb)** | For Ubuntu and Debian: [download the package](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.deb) and open it, or run `sudo apt install ./claude-multi-desktop.deb` in the folder it is in. Other systems: the three lines [below](#linux). |
| **Claude Code plugin** | `/plugin marketplace add jackson-cmd/claude-multi-desktop`, then `/plugin install account-handoff@multi-desktop`. It adds the hand-over skill only, not the command. |

The installer and the app are not signed with an Apple Developer ID, so macOS blocks them the first time you open them; see below. Homebrew, and the app installed with `bar --install`, need no extra step. Releases before 0.1.5 also carried a small window app, **Claude Multi Desktop**; the menu bar app does everything it did, and the installer removes it.

### Windows

**With a double-click:** download [claude-multi-desktop-setup.cmd](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop-setup.cmd) and double-click it. It downloads the script below, runs its `install`, asks for a name such as Work, puts **Claude Work** in the Start menu and opens it. Run it again for another account or to update the command. Windows may show *Windows protected your PC* for a file it has not seen often: click **More info**, then **Run anyway**. The file is a short script, and Notepad opens it if you want to read it first.

**In PowerShell:**

```powershell
irm https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.ps1 -OutFile "$env:TEMP\claude-multi-desktop.ps1"
powershell -ExecutionPolicy Bypass -File "$env:TEMP\claude-multi-desktop.ps1" install
```

`install` copies the script to `%USERPROFILE%\.claude-multi-desktop` and puts that folder on your `Path`, so `claude-multi-desktop` works in every new terminal. It needs no administrator rights. Run the same lines again to update it. To uninstall, remove your accounts, then delete that folder and take it off your `Path`.

### Linux

**Ubuntu and Debian:** download [claude-multi-desktop.deb](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.deb) and open it, or install it from a terminal in the folder it is in:

```bash
sudo apt install ./claude-multi-desktop.deb
```

The package puts the command in `/usr/bin` and needs `python3`. Install a newer package to update it; `sudo apt remove claude-multi-desktop` uninstalls it.

**Any Linux,** without a package:

```bash
mkdir -p ~/.local/bin
curl -fsSL https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop -o ~/.local/bin/claude-multi-desktop
chmod +x ~/.local/bin/claude-multi-desktop
```

If your shell does not find the command, log out and in again: Ubuntu and Debian put `~/.local/bin` on the `PATH` at login once it exists. Run the same lines again to update it. To uninstall, remove your accounts and delete that file. Use one of the two ways, not both.

### If macOS blocks the app or installer

If macOS says *"Apple could not verify 'Claude Multi Desktop Bar' is free of malware"*, allow it once: on macOS 15 and later, click **Done**, then **Open Anyway** in System Settings → Privacy & Security; on macOS 14 and earlier, right-click the app and choose **Open**. The code is open source.

<details>
<summary>Step by step</summary>

**macOS 15 (Sequoia) and later**

1. Double-click the app (or the `.pkg`) once. When macOS blocks it, click **Done**.
2. Open **System Settings → Privacy & Security** and scroll down to the **Security** section. You will see *"'Claude Multi Desktop Bar' was blocked to protect your Mac."* (for the installer, its file name). Click **Open Anyway**.
3. Enter your Mac login password (or use Touch ID). If macOS asks once more, click **Open Anyway** again. From then on it opens normally.

**macOS 14 (Sonoma) and earlier:** right-click (or Control-click) the app (or the `.pkg`), choose **Open**, then click **Open** in the dialog. You only do this once.

The disk image carries the same steps as a text file next to the app.

</details>

<details>
<summary>Uninstalling the .pkg, the plugin's skill, GitHub Packages, curl and git clone</summary>

**Uninstall the Mac installer:**

Quit the menu bar app (its menu → **Quit Claude Multi Desktop Bar**), then:

```bash
sudo rm /usr/local/bin/claude-multi-desktop
sudo rm -rf "/Applications/Claude Multi Desktop Bar.app"
sudo pkgutil --forget io.github.jackson-cmd.claude-multi-desktop
```

**The Claude Code plugin** adds one skill, `handoff` (also `/account-handoff:handoff`). It hands a task to a Claude Code session in another account using `ListAgents`, `SendMessage` and `claude-multi-desktop peers`, and relays the reply. It refuses to move work to another account because an account has hit a usage limit. Install the `claude-multi-desktop` command with one of the other methods.

**GitHub Packages:** each release is also on [GitHub Packages](https://github.com/jackson-cmd/claude-multi-desktop/pkgs/npm/claude-multi-desktop) as the package `@jackson-cmd/claude-multi-desktop`. Installing from there needs Node.js and a GitHub token, so the methods above are simpler.

**curl, without Homebrew:**

```bash
mkdir -p ~/.local/bin
curl -fsSL https://raw.githubusercontent.com/jackson-cmd/claude-multi-desktop/main/claude-multi-desktop -o ~/.local/bin/claude-multi-desktop
chmod +x ~/.local/bin/claude-multi-desktop
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc   # then open a new terminal
```

**git clone:**

```bash
git clone https://github.com/jackson-cmd/claude-multi-desktop.git
cd claude-multi-desktop
./claude-multi-desktop add Work
```

</details>

## Sign-in and updates

### Signing in

Each account signs in once, in its own window: open its launcher (or run `claude-multi-desktop open NAME`, or choose **Add Account…** in the [menu bar item](#menu-bar)).

**Log in with your email, not Google.** Choose to continue with your email address. Claude emails you a link, not a code. Open the email on your phone, copy the link and paste it into the browser's address bar; tapping it may open the Claude app on the phone instead, which shows no code. The page shows a code: type it into the window of the account you are signing in. Avoid clicking the link on your Mac and avoid **Continue with Google**. Both finish outside that window, and macOS then picks which open Claude window gets the sign-in. It may pick another account's. A code typed into a window stays in that window.

**You log in once.** The sign-in is saved in that account's own folder (`~/Library/Application Support/Claude-NAME`), so closing the window, restarting your Mac, updating Claude Desktop, renaming the launcher or updating claude-multi-desktop all keep it; only removing the account with its sign-in and chats deletes it. To click the link on your Mac instead, quit the other Claude windows first, or tick *Close the other accounts while I log in* in **Add Account…**, which reopens them afterwards.

**Signed into the wrong account, or added one by mistake?** In Settings → Accounts select it and choose **Remove Account…** with *Also delete its sign-in and chats on this Mac* ticked (or run `claude-multi-desktop remove NAME --delete-data`). Then add it again and log in with the right email.

### When Claude Code asks you to sign in again

Claude Desktop gets Claude Code a token that lasts up to a year, and claude.ai gives one only while the account's sign-in is recent. When the sign-in is too old, Claude keeps asking you to sign in again, even though chats still work. At times claude.ai first wants you to approve Claude in a new Code session; if nobody does within a day or two, the sign-in counts as too old. Claude writes the reason only in its log.

The menu bar app reads that log (`~/Library/Logs/Claude/main*.log`) and each account's sign-in date. When an open account needs you, the menu bar shows a red **!**, the account's line turns red, and you get one notification. Then:

- **Sign In Again to Claude NAME for Claude Code…** brings the window forward on its Code tab. Sign in as in [signing in](#signing-in). If the window offers no sign-in, click the account name at the bottom left, then **Log out**, and log in again. Logging out stops that account's running Code sessions, so do it when they are done. Once you are signed in, the app opens a new Code session in that window.
- **Approve Claude in Claude NAME…** opens a new Code session, where claude.ai shows the approval. Click **Approve** right away.

When Claude has the token, the red goes away and a notification says so. A closed account is shown only once you open it. Opening the Code session for you needs Accessibility access; without it the app tells you which menu items to choose. Settings → General turns all of this off.

### Updating Claude Desktop

Every account runs the same Claude.app, so one update covers all of them. Claude installs a downloaded update only when it quits and no other Claude window is open, which never happens while several accounts are open. Choose **Update Claude to … and reopen accounts** in the [menu bar item](#menu-bar), or run:

```bash
claude-multi-desktop update
```

It checks that the update is signed by the same developer as your Claude.app, quits Claude in every account (as ⌘Q does; answer any question about unsaved work), installs the update and reopens the accounts that were open. `update --check` only says whether an update is waiting; with nothing downloaded, `update` changes nothing. Launchers never need remaking after a Claude update. If a window comes back on the wrong account after Claude restarts itself, quit it and open it from its launcher.

<details>
<summary>Updating by hand</summary>

1. Quit every Claude window: run `claude-multi-desktop quit --all`, or press ⌘Q in each one.
2. Open Claude the normal way, or from your **Claude Main** launcher, and install the update when Claude offers it (or choose Claude → Check for Updates).
3. Open your other accounts again from their launchers.

</details>

### Updating claude-multi-desktop

**The menu bar app updates itself.** Once a day it asks GitHub for the latest release. When there is a newer version, a window shows its release notes with **Install Update**, **Remind Me Later** and **Skip This Version**, and the menu offers it too; **Check for Updates…** in About or **Check Now** in Settings → General asks at once. Installing downloads the release's disk image, checks it against the SHA-256 checksum GitHub lists for it, checks that the app inside is Claude Multi Desktop Bar of that version with an intact signature, puts it in place of the running copy and opens it again. With *Download and install updates automatically* ticked, the update is fetched by itself and goes in when the app next quits, or at once with **Restart to Update** in the menu. A copy the Mac installer put in `/Applications` belongs to you after this release's installer runs; a copy that still needs an administrator password offers the installer instead. The command bundled inside the app is updated with it.

For the command on its own, run the same tool you installed with: `brew upgrade claude-multi-desktop`, a newer `.pkg` or `.dmg` from the [latest release](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest), `pipx upgrade claude-multi-desktop` (`uvx` always runs the latest), the setup file for Windows again, a newer `.deb`, the same curl line, `git pull`, or `/plugin marketplace update multi-desktop` for the plugin. Launchers you already made keep working, because they only open Claude.app. If you installed with npm before, the npm package stays at 0.1.2: run `npm uninstall -g claude-multi-desktop` and install with one of the methods in [Install](#install).

## Icons and names

By default a launcher gets a coloured square with the first letter of its name. You can pick another look when you add it, or change it later in Settings → Accounts (name, icon style, colour or a picture), or in Terminal:

```bash
claude-multi-desktop add Work --icon claude                  # your Claude icon with a coloured letter badge
claude-multi-desktop add Home --icon ~/Pictures/home.png     # any PNG, JPEG, HEIC or ICNS picture
claude-multi-desktop icon Work --icon claude --color 2E9D6A  # change an existing launcher's icon
claude-multi-desktop rename Work Office                      # rename a launcher; sign-in and chats stay
```

`--icon claude` draws the badge on your Mac from the Claude.app you have installed; nothing from Anthropic is shipped with this tool. `rename` keeps the account's sign-in and chats, and the account's folder (for example `Claude-Work`) keeps its name.

> **One limit.** The custom icon belongs to the launcher, so you see it in Finder, Spotlight and Launchpad. Once a window is open, the Dock shows the normal Claude icon and name for it, because Claude.app decides that and this tool never modifies Claude.app.

## How it works

<p align="center"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/how-it-works.svg" alt="One Claude.app opens one window per account. Each window has its own sign-in and chats. Main and Work read one shared ~/.claude, so their Claude Code sessions can message each other. Personal is kept separate and reads its own ~/.claude-personal." width="860"></p>

Claude Desktop is an Electron app. Electron lets one app run several times if each copy keeps its data in a different folder, which the `--user-data-dir` flag sets. A launcher made by `add Work` contains this one line:

```bash
exec open -n -a "/Applications/Claude.app" --args --user-data-dir="$HOME/Library/Application Support/Claude-Work"
```

`open -n` starts a new copy even when Claude is already running, and the flag gives that copy its own sign-in and chats. Claude Code sessions started from any copy still use `~/.claude` (unless the account is [kept separate](#keep-an-account-separate)), which is why the setup and the session list are shared. The default icon is a coloured square with the first letter of the name, drawn on your Mac when you run `add`. Nothing from Anthropic is shipped; `--icon claude` uses the icon of the Claude you have installed, locally.

## Who it is for

claude-multi-desktop was designed for one person who has two Claude accounts of their own, a personal one and a work one, that cannot be opened in the same window. That happens in two cases:

- **Your personal and work accounts use different email addresses.** Each email is its own sign-in, and Claude Desktop holds one sign-in at a time, so without this tool you sign out of one account to use the other.
- **Your work account came before your personal one.** For example, your employer set up a seat under your work email before you had a personal account, and the personal account you added later is a separate sign-in.

In both cases the tool gives each account its own window, so both stay signed in, while Claude Code keeps one setup for you as a single user.

**Other uses.** The launchers work for any account folder, so the tool can technically run other kinds of profiles too. That is not what it was built for. If you use it outside the two cases above, you do so at your own risk, and the authors accept no responsibility for the consequences.

**Usage quotas.** Running several accounts to farm, pool or stretch usage limits is not supported. Issues and pull requests that ask for help with that will be closed.
