# claude-multi-desktop

**Run several Claude Desktop accounts at the same time on one Mac.** Each window keeps its own sign-in, all of them share one Claude Code setup (`~/.claude`), and a Claude Code session in one account can send a message to a session in another. A free menu bar item shows every account's usage live and updates Claude for all of them in one click.

One bash script · no dependencies · never modifies Claude.app · macOS

> **Unofficial, for legitimate use only.** It is built for one person with a personal and a work Claude account (see [who it is for](#who-it-is-for)). Do not use it to get around usage limits or to share accounts; using several accounts to abuse usage quotas is not supported. See the [disclaimer](#disclaimer).

[![tests](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml/badge.svg)](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)
![macOS](https://img.shields.io/badge/platform-macOS-lightgrey.svg)

<p align="center"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/demo.gif" alt="A 20-second demo: claude-multi-desktop add Work makes a launcher; the Work and Personal accounts open in two windows, each with its own sign-in, sharing one ~/.claude; a Claude Code session in the Work account messages a session in the Personal account; the menu bar item shows each account's usage and offers a one-click Claude update. The accounts and figures are examples." width="860"></p>

**On this page:** [Quick start](#quick-start) · [What it does](#what-it-does) · [Menu bar](#menu-bar) · [Sessions across accounts](#sessions-talk-across-accounts) · [What is shared](#what-is-shared-and-what-is-not) · [Commands](#commands) · [Install](#install) · [Sign-in and updates](#sign-in-and-updates) · [Other tools](#other-tools) · [FAQ](#faq) · [Website](https://jackson-cmd.github.io/claude-multi-desktop/)

## Quick start

You need macOS and [Claude Desktop](https://claude.ai/download) in `/Applications`.

```bash
brew install jackson-cmd/tap/claude-multi-desktop
claude-multi-desktop add Work            # a launcher called "Claude Work" with its own sign-in
claude-multi-desktop open Work           # opens a second Claude window; sign in with your other account
claude-multi-desktop add Main --default  # a launcher for the account you already use
```

You now have **Claude Work** and **Claude Main** in `~/Applications`, where Spotlight, Launchpad and the Dock find them. Click whichever account you want; both stay open side by side. While another account is open, the normal Claude icon only brings that window forward, so use **Claude Main** to open your first account. Each account signs in once, in its own window, and stays signed in after that.

No Homebrew, or would you rather not use Terminal? [Install](#install) lists a Mac installer, a disk image with a double-click app, npm, PyPI and a Claude Code plugin.

## What it does

Other tools keep every account fully separate, Claude Code setup included. This one keeps the sign-ins separate and lets the accounts share the rest.

| Problem | Without it | With claude-multi-desktop |
|---|---|---|
| Only one account at a time | Opening Claude again brings the same window back, so you sign out and in to switch accounts | Each account gets its own launcher and window, and all of them stay signed in |
| Setup copied by hand | Skills, `CLAUDE.md`, memory and MCP servers set up in one account are missing in the other | Every account reads the same `~/.claude`, so you set things up once ([what is shared](#what-is-shared-and-what-is-not)) |
| Copy and paste between accounts | A session in one account cannot reach a session in another | Sessions see each other and message across accounts ([how](#sessions-talk-across-accounts)) |
| Claude does not update | Claude downloads an update, but its installer gives up ("App Still Running") while another account's window is open | `claude-multi-desktop update`, or one click in the [menu bar](#menu-bar), quits every account, installs the update and reopens the accounts |
| Usage you cannot see | Each account's limits are in its own settings window, and the figures Claude saves on disk can be a day old | The menu bar shows every account's 5-hour and weekly usage, live, with reset times |
| Login lands in the wrong window | Claude returns the browser login to one of its open windows, which may be another account's | **Add Account…** can close the other accounts while you log in and reopen them afterwards |
| Which window is which | Every window looks like the same Claude | Each launcher gets its own name, colour and icon ([icons and names](#icons-and-names)), and `status` lists every account and whether it is open |

It is one bash script you can read in five minutes. Each launcher opens the Claude.app you already have with Electron's public `--user-data-dir` flag: it makes no copy of Claude.app, re-signs nothing and runs nothing in the background, and Claude's own updates reach every account ([how it works](#how-it-works)).

## Menu bar

**Claude Multi Desktop Bar** puts a small item in the menu bar, such as `W 42% · P 61%`. It is free and open source under the same MIT license, with no license key, trial or account. It comes with the installer and the disk image: the installer puts it in `/Applications`, and from the disk image you drag it there. If you installed with Homebrew, npm or PyPI, take it from the disk image, or build it from a clone with `packaging/menubar/build.sh ~/Applications` (needs Xcode or the Command Line Tools).

- **Usage at a glance.** Each open account's weekly or 5-hour usage. With **Live Usage from claude.ai** on, the figures are current, show when each limit resets and cost none of your usage; otherwise they are what Claude Desktop last recorded, dimmed when older than three hours.
- **Switch accounts.** Click an account (or press ⌘1 to ⌘9) to bring its window forward or open it. Accounts from launchers you made by hand show up too.
- **Add an account.** **Add Account…** (⌘N) makes the launcher, opens the window and notices when you have logged in.
- **Update in one click.** When Claude has downloaded an update, an arrow appears and the first menu item installs it for every account, as `update` does. **Check for Claude Updates** asks a running Claude to check.
- **Quit** one account or all of them, **Open All Accounts**, **Open at Login**.

### Permissions macOS asks for

Two features ask macOS for permission the first time you use them: live usage asks for keychain access, and Check for Claude Updates asks for Accessibility. Everything else works without either. Without live usage the item reads only files on your Mac and runs the `claude-multi-desktop` script inside it; it never signs in anywhere or sends anything. `claude-multi-desktop status` prints the recorded figures in Terminal.

<details>
<summary>What each permission is for, and how to take it back</summary>

| Feature | What macOS shows | What to do | Why |
|---|---|---|---|
| **Live Usage from claude.ai** (off until you turn it on in the menu) | *Claude Multi Desktop Bar wants to use your confidential information stored in "Claude Safe Storage" in your keychain.* | Type your Mac login password and click **Always Allow** (**Allow** asks again next time; **Deny** keeps the recorded figures) | Claude Desktop keeps each account's sign-in in that account's folder, encrypted with the key it stores in your keychain under that name. The item reads the sign-in with that key and asks claude.ai for that account's usage, the same request Claude's usage settings make, every five minutes and when you open the menu (at most once a minute). The sign-in stays in memory and is sent only to `https://claude.ai`. |
| **Check for Claude Updates** | *"Claude Multi Desktop Bar" would like to control this computer using accessibility features.* | Open System Settings → Privacy & Security → Accessibility, turn on **Claude Multi Desktop Bar**, then choose the item again | It presses Claude's own **Check for Updates…** menu item in a running Claude window for you. |

If you build the item yourself, each new build counts as a new app to macOS, so both questions come back once after every build. To take a permission back: Keychain Access → login → "Claude Safe Storage" → Access Control for the first, and the Accessibility list for the second.

</details>

## Sessions talk across accounts

Every account records its running Claude Code sessions in the same place, so a session in one account can see the sessions in another and send one a message with Claude Code's built-in `ListAgents` and `SendMessage` tools. This works in the **Code** tab of Claude Desktop (tested with Claude Code 2.1). Open a session in any account and ask in plain words:

- *"List the other Claude sessions running on this Mac."* Claude calls `ListAgents` and shows sessions from every account.
- *"Send the session called build fix in my Work account this summary and ask it to run the tests."* Claude calls `SendMessage` and the Work session picks it up.
- *"When it replies, tell me what it found."* Replies come back the same way.

For example, you can draft a plan in your personal account and hand the implementation to a session in your work account, with the shared skills and `CLAUDE.md` on both sides. The [Claude Code plugin](#install) packages this hand-over as a skill. From the terminal, `peers` shows which session runs in which account:

```text
$ claude-multi-desktop peers
ACCOUNT        STATUS SESSION
Personal       idle   trip planning
Work           busy   build fix
default        idle   paper review
```

`peers` reads Claude Code's local session list, so a future Claude release may change what it can show.

## What is shared and what is not

| | Separate in each account | Shared by every account |
|---|:---:|:---:|
| Sign-in, plan, chats and projects | ✓ | |
| Desktop settings, connectors, extensions, `claude_desktop_config.json` | ✓ | |
| Claude Code skills, commands, agents, hooks, `settings.json` | | ✓ |
| `CLAUDE.md` and Claude Code memory | | ✓ |
| Claude Code MCP servers | | ✓ |
| List of running Claude Code sessions (what makes messaging work) | | ✓ |

Claude Desktop keeps each account in its own folder under `~/Library/Application Support/` (`Claude` for your first account, `Claude-Work`, `Claude-Personal`, …). Claude Code keeps its setup in `~/.claude` (and `~/.claude.json`), and the launchers leave both alone, so every account uses the same ones.

**Shared means shared.** Memory or `CLAUDE.md` text written in one account is visible to the others. If work data must stay inside the work account, use a tool that isolates Claude Code too (see [Other tools](#other-tools)).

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
| `peers` | Show the Claude Code sessions running in every account |
| `remove NAME` | Delete the launcher and keep the account's sign-in and chats |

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
| `remove NAME --delete-data` | Also delete that account's folder (asks you to type the name; never touches your first account) |

Launchers go to `~/Applications`; set `CMD_APPS_DIR` to put them elsewhere. If Claude.app is not in `/Applications` or `~/Applications`, set `CLAUDE_APP=/path/to/Claude.app`.

</details>

## Install

| Method | How |
|---|---|
| **Homebrew** (shortest) | `brew install jackson-cmd/tap/claude-multi-desktop` |
| **Mac installer (.pkg)** | Download the `.pkg` from the [latest release](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest) and open it. It installs the command to `/usr/local/bin` and the double-click app **Claude Multi Desktop** to `/Applications`. |
| **Disk image (.dmg)** | Download the `.dmg` from the same release page and drag **Claude Multi Desktop** to Applications. You never need Terminal: the app asks for an account name, an icon style and a colour, makes the launcher and opens it, and can also open, quit, rename or remove launchers, install a Claude update and repair launchers. The menu bar item comes on the same disk image. |
| **npm** | `npx claude-multi-desktop add Work` runs it without installing; `npm install -g claude-multi-desktop` installs the command |
| **PyPI** | `uvx claude-multi-desktop add Work` runs it without installing; `pipx install claude-multi-desktop` (or `uv tool install`) installs the command |
| **Claude Code plugin** | `/plugin marketplace add jackson-cmd/claude-multi-desktop`, then `/plugin install account-handoff@multi-desktop`. It adds the hand-over skill only, not the command. |

The installer and the app are not signed with an Apple Developer ID, so macOS blocks them the first time you open them; see below. Homebrew needs no extra step.

### If macOS blocks the app or installer

If macOS says *"Apple could not verify 'Claude Multi Desktop' is free of malware"* (or the same about Claude Multi Desktop Bar), allow it once: on macOS 15 and later, click **Done**, then **Open Anyway** in System Settings → Privacy & Security; on macOS 14 and earlier, right-click the app and choose **Open**. The code is open source.

<details>
<summary>Step by step</summary>

**macOS 15 (Sequoia) and later**

1. Double-click the app (or the `.pkg`) once. When macOS blocks it, click **Done**.
2. Open **System Settings → Privacy & Security** and scroll down to the **Security** section. You will see *"'Claude Multi Desktop' was blocked to protect your Mac."* (for the installer, its file name). Click **Open Anyway**.
3. Enter your Mac login password (or use Touch ID). If macOS asks once more, click **Open Anyway** again. From then on it opens normally.

**macOS 14 (Sonoma) and earlier:** right-click (or Control-click) the app (or the `.pkg`), choose **Open**, then click **Open** in the dialog. You only do this once.

The disk image carries the same steps as a text file next to the app.

</details>

<details>
<summary>Uninstalling the .pkg, the plugin's skill, GitHub Packages, curl and git clone</summary>

**Uninstall the Mac installer:**

```bash
sudo rm /usr/local/bin/claude-multi-desktop
sudo rm -rf "/Applications/Claude Multi Desktop.app"
sudo pkgutil --forget io.github.jackson-cmd.claude-multi-desktop
```

**The Claude Code plugin** adds one skill, `handoff` (also `/account-handoff:handoff`). It hands a task to a Claude Code session in another account using `ListAgents`, `SendMessage` and `claude-multi-desktop peers`, and relays the reply. It refuses to move work to another account because an account has hit a usage limit. Install the `claude-multi-desktop` command with one of the other methods.

**GitHub Packages:** the npm package is also on [GitHub Packages](https://github.com/jackson-cmd/claude-multi-desktop/pkgs/npm/claude-multi-desktop) as `@jackson-cmd/claude-multi-desktop`. Installing from there needs a GitHub token, so the npm lines above are simpler.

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

Each account signs in once, in its own window: open its launcher (or run `claude-multi-desktop open NAME`, or choose **Add Account…** in the [menu bar item](#menu-bar)), click **Log in** and finish in the browser. The sign-in is saved in that account's own folder (`~/Library/Application Support/Claude-NAME`), so closing the window, restarting your Mac, updating Claude Desktop, renaming the launcher or updating claude-multi-desktop all keep it; only `remove NAME --delete-data` deletes it. If the browser sends the sign-in back to the wrong window, quit the other Claude windows first, or tick *Close the other accounts while I log in* in **Add Account…**, which reopens them afterwards.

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

Run the same tool you installed with: `brew upgrade claude-multi-desktop`, a newer `.pkg` or `.dmg` from the [latest release](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest), `npm install -g claude-multi-desktop@latest`, `pipx upgrade claude-multi-desktop` (`uvx` always runs the latest), the same curl line, `git pull`, or `/plugin marketplace update multi-desktop` for the plugin. Launchers you already made keep working, because they only open Claude.app.

## Icons and names

By default a launcher gets a coloured square with the first letter of its name. You can pick another look when you add it, or change it later:

```bash
claude-multi-desktop add Work --icon claude                  # your Claude icon with a coloured letter badge
claude-multi-desktop add Home --icon ~/Pictures/home.png     # any PNG, JPEG, HEIC or ICNS picture
claude-multi-desktop icon Work --icon claude --color 2E9D6A  # change an existing launcher's icon
claude-multi-desktop rename Work Office                      # rename a launcher; sign-in and chats stay
```

`--icon claude` draws the badge on your Mac from the Claude.app you have installed; nothing from Anthropic is shipped with this tool. `rename` keeps the account's sign-in and chats, and the account's folder (for example `Claude-Work`) keeps its name.

> **One limit.** The custom icon belongs to the launcher, so you see it in Finder, Spotlight and Launchpad. Once a window is open, the Dock shows the normal Claude icon and name for it, because Claude.app decides that and this tool never modifies Claude.app.

## How it works

<p align="center"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/how-it-works.svg" alt="One Claude.app opens one window per account. Each window has its own sign-in and chats, all windows read one shared ~/.claude, and Claude Code sessions in different accounts can message each other." width="860"></p>

Claude Desktop is an Electron app. Electron lets one app run several times if each copy keeps its data in a different folder, which the `--user-data-dir` flag sets. A launcher made by `add Work` contains this one line:

```bash
exec open -n -a "/Applications/Claude.app" --args --user-data-dir="$HOME/Library/Application Support/Claude-Work"
```

`open -n` starts a new copy even when Claude is already running, and the flag gives that copy its own sign-in and chats. Claude Code sessions started from any copy still use `~/.claude`, which is why the setup and the session list are shared. The default icon is a coloured square with the first letter of the name, drawn on your Mac when you run `add`. Nothing from Anthropic is shipped; `--icon claude` uses the icon of the Claude you have installed, locally.

## Who it is for

claude-multi-desktop was designed for one person who has two Claude accounts of their own, a personal one and a work one, that cannot be opened in the same window. That happens in two cases:

- **Your personal and work accounts use different email addresses.** Each email is its own sign-in, and Claude Desktop holds one sign-in at a time, so without this tool you sign out of one account to use the other.
- **Your work account came before your personal one.** For example, your employer set up a seat under your work email before you had a personal account, and the personal account you added later is a separate sign-in.

In both cases the tool gives each account its own window, so both stay signed in, while Claude Code keeps one setup for you as a single user.

**Other uses.** The launchers work for any account folder, so the tool can technically run other kinds of profiles too. That is not what it was built for. If you use it outside the two cases above, you do so at your own risk, and the authors accept no responsibility for the consequences.

**Usage quotas.** Running several accounts to farm, pool or stretch usage limits is not supported. Issues and pull requests that ask for help with that will be closed.

## Other tools

Several free tools run more than one Claude Desktop account. They make different choices, and which one fits depends on what you want shared. claude-multi-desktop is macOS only; Windows users, see the last row.

| Tool | Approach | Pick it when | Downside |
|---|---|---|---|
| **claude-multi-desktop** (this) | One bash script and a free menu bar item; separate sign-ins, one shared `~/.claude` | you want one Claude Code setup in every account, sessions that can message across accounts, and live usage plus one-click updates in the menu bar at no cost | An open window shows the regular Claude icon in the Dock; updating Claude closes every account for a moment (they reopen by themselves); live usage reads each account's saved sign-in, so macOS asks once for keychain access |
| [claude-multiprofile](https://github.com/jmdarre-v/claude-multiprofile) | npm tool; separate Desktop and Claude Code profiles, a `doctor` command | you want accounts fully isolated, Claude Code included | Needs Node.js; a skill added to one profile has to be copied or linked into the others |
| [claude-fix](https://github.com/sarhej/claude-fix) | Shell script with isolated launchers and an optional sign-in router | you want isolated launchers installed through Homebrew | An open window shows the regular Claude icon in the Dock; sign-in links can reach the wrong window unless the router is on |
| [Duplex](https://github.com/bnimit/duplex) | SwiftUI app for any Electron app | you want a GUI and other Electron apps too | Only the first copy is free, more need a $9 license; each copy is re-signed on your Mac and keeps its sign-in under a fixed key instead of the macOS keychain |
| [claude-desktop-twins](https://github.com/dakiquang/claude-desktop-twins) | Bash CLI via Homebrew that builds a re-signed copy of Claude.app per account with its own bundle id; a paid menu bar app (Premium) on top | you want each account as its own Mac app with its own Dock icon, Cmd-Tab entry and notifications | Copies do not update themselves in the free CLI, so you rebuild each one after a Claude update; passkeys do not work in the copies; the menu bar, usage per account and one-button updates are in Premium ($9.99), whose usage refreshes go through Claude Code and use a little of the limit |
| [claude-desktop-clone](https://github.com/vodongha/claude-desktop-clone) | PowerShell | you are on Windows | Cowork runs in only one profile at a time |

## FAQ

<details>
<summary><b>How do I use two Claude accounts at the same time on a Mac?</b></summary>

Run `claude-multi-desktop add Work`, open **Claude Work** and sign in with the second account. Your first account keeps working in its own window, and both stay open side by side.

</details>

<details>
<summary><b>Why does opening Claude a second time just bring the same window back?</b></summary>

Claude Desktop allows one running copy per data folder. A launcher from this tool starts Claude with a different data folder, so macOS opens a second, independent window.

</details>

<details>
<summary><b>Do my Claude Code skills, <code>CLAUDE.md</code> and MCP servers work in every account?</b></summary>

Yes. Every account reads the same `~/.claude`, so they are all available everywhere, and a change made in one account shows up in the others the next time a session starts.

</details>

<details>
<summary><b>Can Claude Code sessions in different Claude accounts talk to each other?</b></summary>

Yes. Ask a session to list the other sessions on this Mac and to send one of them a message; it uses Claude Code's `ListAgents` and `SendMessage` tools. See [Sessions talk across accounts](#sessions-talk-across-accounts).

</details>

<details>
<summary><b>Do I need Terminal?</b></summary>

No. The disk image (see [Install](#install)) has a double-click app that asks for a name, an icon style and a colour, makes the launcher and opens it. The command line does the same and also lets you script it.

</details>

<details>
<summary><b>Why does the Dock show the normal Claude icon for an open window?</b></summary>

The custom icon belongs to the launcher. Once a window is open, the Dock icon and name come from Claude.app, and this tool never modifies Claude.app, so they stay as Claude ships them. Start accounts from the launchers, which have their own icons.

</details>

<details>
<summary><b>A launcher stopped opening. What happened?</b></summary>

A launcher remembers where Claude.app was when you made it. If you move Claude.app or reinstall it somewhere else, `list` shows the launcher as `broken` and `claude-multi-desktop doctor --fix` points it at the new place. Sign-ins and chats are not touched.

</details>

<details>
<summary><b>Does this modify, copy or re-sign Claude.app?</b></summary>

No. Launchers only open the Claude.app you already have, with a public Electron flag. Claude's own updates keep working for every account.

</details>

<details>
<summary><b>How do I remove an account or uninstall?</b></summary>

Run `claude-multi-desktop remove Work` to delete the launcher, or `remove Work --delete-data` to delete that account's folder too. To uninstall the tool, remove your launchers and then remove the command the way you installed it (for example `brew uninstall claude-multi-desktop`; the steps for the Mac installer are under [Install](#install)). Your first account is never touched.

</details>

<details>
<summary><b>Is this an official Anthropic tool?</b></summary>

No. It is an independent open-source project and is not affiliated with or endorsed by Anthropic. "Claude" is a trademark of Anthropic. Each account you sign in to remains subject to Anthropic's terms; see the [disclaimer](#disclaimer).

</details>

## Disclaimer

claude-multi-desktop is an independent open-source project. It is not affiliated with, endorsed by or supported by Anthropic. "Claude" and "Claude Desktop" are trademarks of Anthropic.

**Intended use.** The tool is built for one person who keeps a personal and a work Claude account open side by side, as described in [Who it is for](#who-it-is-for). Any other use, such as running other kinds of profiles, is outside its intended use and entirely at your own risk.

**Acceptable use.** Use this tool only for legitimate purposes and only with Claude accounts you are entitled to use. Do not use it:

- to abuse usage quotas, that is, to get around, farm, pool or stretch usage limits, rate limits or plan restrictions, for example by switching to another account to keep working after one has reached its limit. This project does not support such use;
- to share accounts or sign-ins with other people, or to use accounts that are not yours;
- for anything that Anthropic's Consumer Terms, Commercial Terms or Usage Policy, or your employer's rules, do not allow.

You are responsible for how you use your accounts. Anthropic may restrict or close accounts that break its terms, and the authors of this project accept no responsibility for that or for any other consequence of using it. The software is provided "as is", without warranty of any kind (see [LICENSE](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)).

## Development

`bash tests/test.sh` runs the tests in a temporary home folder with a stand-in Claude.app. They create, list, repair and remove launchers, check the icon and the plist, quit stand-in Claude processes and map fake sessions to accounts, without ever opening Claude. CI runs them on macOS together with ShellCheck. The demo at the top is drawn from [`demo/demo.html`](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/demo/demo.html) and rebuilt with `python3 demo/render.py`.

[Changelog](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md) · [MIT License](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)
