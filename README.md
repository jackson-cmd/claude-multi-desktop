# claude-multi-desktop

<!-- languages -->
**English** | [简体中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-CN.md) | [繁體中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-TW.md) | [日本語](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ja.md) | [한국어](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ko.md) | [Español](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.es.md) | [Français](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.fr.md) | [Deutsch](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.de.md) | [Português](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.pt-BR.md)
<!-- /languages -->

**Run several Claude Desktop accounts at the same time, on macOS, Windows and Linux.** Each window keeps its own sign-in. For Claude Code you choose per account. Shared accounts use one setup, and their sessions can message each other. A separate account has its own sessions, memory, skills and `CLAUDE.md`. On a Mac, a free menu bar item also shows every account's usage live and updates Claude for all of them in one click.

<p>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-macos.svg" alt="Download for macOS" height="32"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop-setup.cmd"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-windows.svg" alt="Download for Windows" height="32"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.deb"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-linux.svg" alt="Download for Linux" height="32"></a>
</p>

- **macOS:** open the disk image, drag **Claude Multi Desktop Bar** to Applications and open it. Its Settings window adds your accounts.
- **Windows:** double-click the file and type a name for the new account, such as Work. **Claude Work** opens with its own sign-in.
- **Linux** (Ubuntu and Debian): open the `.deb` to install it, then run `claude-multi-desktop add Work`.

You need [Claude Desktop](https://claude.ai/download). macOS asks once before it opens the app: [what to click](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#if-macos-blocks-the-app-or-installer). If Windows shows *Windows protected your PC*, click **More info**, then **Run anyway**.

One script for each system, with nothing else to install. It never modifies Claude.

> **Unofficial, for legitimate use only.** It is built for one person with a personal and a work Claude account (see [who it is for](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for)). Do not use it to get around usage limits or to share accounts; using several accounts to abuse usage quotas is not supported. See the [disclaimer](#disclaimer).

[**Manual: how to use it**](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) · [Website](https://jackson-cmd.github.io/claude-multi-desktop/) · [Full guide](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md) · [What has been tested](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-has-been-tested) · [Other tools](#other-tools) · [FAQ](#faq) · [Changelog](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md)

[![tests](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml/badge.svg)](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)

<p align="center"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/demo.gif" alt="A 75-second demo: claude-multi-desktop add Work makes a launcher; the Work and Personal accounts open in two windows, each with its own sign-in, sharing one ~/.claude; the name of a Claude Code session in the Work account is copied from the menu bar and pasted into a session in the Personal account, which asks it where it stopped and takes over its work; a checkbox in Settings then keeps the Work account separate, and the one shared folder becomes two, ~/.claude-work for Work and ~/.claude for the others; the menu bar item shows each account's usage and offers a one-click Claude update; a hard usage limit is set for the Work account in Settings, and when it is reached a window says so and its Claude Code sessions pause, until they are resumed from the menu, opened with a keyboard shortcut. The accounts and figures are examples." width="860"></p>

## Quick start

The download buttons at the top are the short way. To install the command in a terminal instead:

**macOS**

```bash
brew install jackson-cmd/tap/claude-multi-desktop
```

**Windows 10 and 11**, in PowerShell; open a new terminal afterwards:

```powershell
irm https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.ps1 -OutFile "$env:TEMP\claude-multi-desktop.ps1"
powershell -ExecutionPolicy Bypass -File "$env:TEMP\claude-multi-desktop.ps1" install
```

**Linux**; log out and in again if the command is not found afterwards:

```bash
mkdir -p ~/.local/bin
curl -fsSL https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop -o ~/.local/bin/claude-multi-desktop
chmod +x ~/.local/bin/claude-multi-desktop
```

Then, on every system:

```bash
claude-multi-desktop add Work            # a launcher called "Claude Work" with its own sign-in
claude-multi-desktop open Work           # opens a second Claude window; log in with your other account's email
claude-multi-desktop add Main --default  # a launcher for the account you already use
```

You now have **Claude Work** and **Claude Main** with your other apps: in Spotlight and Launchpad on a Mac, in the Start menu on Windows, in the applications menu on Linux. Click whichever account you want; both stay open side by side. While another account is open, the normal Claude icon only brings that window forward, so use **Claude Main** to open your first account. Each account signs in once, in its own window, and stays signed in after that. Log in with your email address, not Continue with Google. Claude emails a link: open it on your phone and type the code that page shows into the account's window. Clicked on this computer, the link or the Google sign-in can land in another account's window.

New to it? On a Mac, the [manual](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) goes from the install to your second account and everyday use, step by step, with pictures. What is different on the other systems is in [Windows and Linux](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux).

Rather click than type? On a Mac, `claude-multi-desktop bar --install` adds the [menu bar app](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar), whose Settings window adds, renames, restyles and removes accounts. No Homebrew? [Download the disk image](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg) and drag the app to Applications, or see [Install](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) for the other ways: a Mac installer (it also adds the command), PyPI and a Claude Code plugin.

## Why it is different

Most other tools make this choice for you. Here the sign-ins are always separate, and one checkbox per account decides whether its Claude Code is shared or separate.

- **Shared: one Claude Code setup for every account.** This is the default. Skills, `CLAUDE.md`, memory and MCP servers set up in one account work in all of them, because every account reads the same `~/.claude`. [What is shared →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-is-shared-and-what-is-not)
- **Separate: a Claude Code of its own.** Tick the box and the account gets its own sessions, memory, skills, `CLAUDE.md`, settings and MCP servers, so from then on its work stays in that account. Its earlier sessions come along, and you can switch back at any time. [How →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **Sessions talk across shared accounts.** A session's name is its address: copy the name of a Claude Code session in one account, give it to a session in another, and that session messages it with Claude Code's built-in `ListAgents` and `SendMessage` tools, for example to take over its work. [How →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address)
- **A free menu bar app on macOS.** Every account's 5-hour and weekly usage, live, with reset times; switching accounts; one click that installs a downloaded Claude update for every account; and a Settings window to rename, restyle, reorder or remove accounts. No license key, trial or account. [Menu bar →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar)
- **Claude stays as it ships.** Each launcher opens the Claude you already have with Electron's public `--user-data-dir` flag: it makes no copy of Claude, re-signs nothing and runs nothing in the background, and Claude's own updates reach every account. [How it works →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#how-it-works)

## What you can do

The menu bar app and its Settings are for macOS. The commands work on every system, except `update` and `bar`.

| You want to | Start with | Guide |
|---|---|---|
| Open another account in its own window | `claude-multi-desktop add Work` | [commands](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| See every account's usage and switch accounts from the menu bar | Claude Multi Desktop Bar | [menu bar](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| Hand work to a Claude Code session in another account | copy its name (menu bar or `claude-multi-desktop peers`), then ask Claude Code | [sessions across accounts](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address) |
| Choose whether an account shares Claude Code with the others or keeps its own | Settings → Accounts → Claude Code, or `claude-multi-desktop separate Work` / `share Work` | [separate accounts](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate) |
| Install a Claude update while several accounts are open | `claude-multi-desktop update` | [updating Claude](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#updating-claude-desktop) |
| Get a warning before an account runs out, or pause its Claude Code sessions at a limit you set | Settings → Accounts → Usage limits | [usage limits](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#usage-limits) |
| Open the menu bar menu from any app | Settings → General → Shortcut | [menu bar](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| See which accounts are open and their recorded usage | `claude-multi-desktop status` | [commands](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| Give each launcher its own icon and name, or change them later | Settings → Accounts, or `claude-multi-desktop add Work --icon claude` | [icons and names](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#icons-and-names) |
| Do it all without Terminal | the menu bar app (installer, disk image or `bar --install`) | [install](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) |
| Repair a launcher after Claude.app moved | `claude-multi-desktop doctor --fix` | [commands](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| Remove an account, or one signed in by mistake | Settings → Accounts → Remove Account…, or `claude-multi-desktop remove Work --delete-data` | [commands](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |

## What's new

- **0.2.0** · **Windows and Linux**: the same commands, with each account in the Start menu or the applications menu. [Windows and Linux →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux)
- **0.1.8** · **Shared or separate, your choice for each account**: a checkbox in Settings → Accounts gives an account its own sessions, memory, skills, `CLAUDE.md` and MCP servers, starting from a copy of yours. Untick it to share again. [Separate accounts →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **0.1.7** · **See when Claude Code needs a new sign-in**: the menu bar turns red when claude.ai stops giving an account's Claude Code its token, says whether to sign in again or approve Claude, and opens a new Code session once you have signed in. An account that Claude closed for an update opens again. [Sign-ins →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#when-claude-code-asks-you-to-sign-in-again)

Every release is in the [changelog](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md).

## Other tools

Several free tools run more than one Claude Desktop account. They make different choices, and which one fits depends on what you want shared.

| Tool | Approach | Pick it when | Downside |
|---|---|---|---|
| **claude-multi-desktop** (this) | One script for macOS, Windows and Linux, and a free menu bar item on macOS; separate sign-ins; each account shares one `~/.claude` or has its own | you want to choose per account between a shared Claude Code setup, with sessions that message across accounts, and a separate one, and on a Mac live usage plus one-click updates in the menu bar at no cost | An open window shows the regular Claude icon; on a Mac, updating Claude closes every account for a moment (they reopen by themselves); live usage reads each account's saved sign-in, so macOS asks once for keychain access |
| [claude-multiprofile](https://github.com/jmdarre-v/claude-multiprofile) | npm tool; separate Desktop and Claude Code profiles, a `doctor` command | you want every account isolated from the start, Claude Code included | Needs Node.js; a skill added to one profile has to be copied or linked into the others |
| [claude-fix](https://github.com/sarhej/claude-fix) | Shell script with isolated launchers and an optional sign-in router | you want isolated launchers installed through Homebrew | An open window shows the regular Claude icon in the Dock; sign-in links can reach the wrong window unless the router is on |
| [Duplex](https://github.com/bnimit/duplex) | SwiftUI app for any Electron app | you want a GUI and other Electron apps too | Only the first copy is free, more need a $9 license; each copy is re-signed on your Mac and keeps its sign-in under a fixed key instead of the macOS keychain |
| [claude-desktop-twins](https://github.com/dakiquang/claude-desktop-twins) | Bash CLI via Homebrew that builds a re-signed copy of Claude.app per account with its own bundle id; a paid menu bar app (Premium) on top | you want each account as its own Mac app with its own Dock icon, Cmd-Tab entry and notifications | Copies do not update themselves in the free CLI, so you rebuild each one after a Claude update; passkeys do not work in the copies; the menu bar, usage per account and one-button updates are in Premium ($9.99), whose usage refreshes go through Claude Code and use a little of the limit |
| [claude-desktop-clone](https://github.com/vodongha/claude-desktop-clone) | PowerShell, for Windows; profiles share Claude Code by default | you only use Windows | Cowork runs in only one profile at a time |

## FAQ

<details>
<summary>Two accounts at once, shared skills and <code>CLAUDE.md</code>, sessions across accounts, Terminal, the Dock icon, broken launchers, uninstalling, and whether this is official</summary>

### How do I use two Claude accounts at the same time?

Run `claude-multi-desktop add Work`, open **Claude Work** and log in with the second account's email address. Open the emailed link on your phone and type the code it shows into the Claude Work window. Your first account keeps working in its own window, and both stay open side by side.

### How do I run two Claude Desktop accounts on Windows?

Run the [install lines](#quick-start) in PowerShell, open a new terminal and run `claude-multi-desktop add Work`. Claude Work is then in the Start menu and opens in its own window with its own sign-in. It works on Windows 10 and 11. The menu bar app, live usage and one-click updates are for macOS only. [Step by step](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-windows.html)

### How do I run two Claude Desktop accounts on Linux?

Run the [install lines](#quick-start) in a terminal, then `claude-multi-desktop add Work`. Claude Work is then in the applications menu and opens in its own window with its own sign-in. It is tested on Ubuntu 22.04 and 24.04 with Claude Desktop from Anthropic's package. The menu bar app, live usage and one-click updates are for macOS only. [Step by step](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-linux.html)

### Why does opening Claude a second time just bring the same window back?

Claude Desktop allows one running copy per data folder. A launcher from this tool starts Claude with a different data folder, so a second, independent window opens.

### Do my Claude Code skills, `CLAUDE.md` and MCP servers work in every account?

Yes. Every account reads the same `~/.claude`, so they are all available everywhere, and a change made in one account shows up in the others the next time a session starts. The exception is an account you [keep separate](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate).

### Can I keep the Claude Code sessions and memory of two accounts separate?

Yes. In Settings → Accounts, tick **Keep sessions and setup separate from my other accounts**, or run `claude-multi-desktop separate Work`. The account then has its own sessions, memory, skills, `CLAUDE.md`, settings and MCP servers. Untick it, or run `share Work`, to share again. [Details](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)

### Can Claude Code sessions in different Claude accounts talk to each other?

Yes, while both accounts share Claude Code. A session's name is its address: copy the name of a session in one account (from the menu bar or `claude-multi-desktop peers`) and ask a session in another account to message it or take over its work. It uses Claude Code's `ListAgents` and `SendMessage` tools, and replies come back by themselves. See [Sessions talk across accounts](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#sessions-talk-across-accounts).

### Do I need Terminal?

On a Mac, no. The menu bar app (on the Mac installer and the disk image, see [Install](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)) adds an account with a name and an icon style and opens its window; its Settings window renames it, changes its icon and colour, or removes it. The command line does the same and also lets you script it. On Windows and Linux you add an account with one command and then open it from the menu.

### Why does an open window show the normal Claude icon?

The custom icon belongs to the launcher. Once a window is open, its icon and name in the Dock or the taskbar come from Claude, and this tool never modifies Claude. Start accounts from the launchers, which have their own icons.

### A launcher stopped opening. What happened?

A launcher remembers where Claude.app was when you made it. If you move Claude.app or reinstall it somewhere else, `list` shows the launcher as `broken` and `claude-multi-desktop doctor --fix` points it at the new place. Sign-ins and chats are not touched.

### Does this modify, copy or re-sign Claude?

No. Launchers only open the Claude you already have, with a public Electron flag. Claude's own updates keep working for every account.

### How do I remove an account or uninstall?

In the menu bar app, open Settings → Accounts, select the account and choose **Remove Account…**; tick *Also delete its sign-in and chats on this Mac* to remove an account you signed in to by mistake. In Terminal, `claude-multi-desktop remove Work` deletes the launcher, and `remove Work --delete-data` deletes that account's folder too. To uninstall the tool, remove your launchers and then remove the command the way you installed it (for example `brew uninstall claude-multi-desktop`; the steps for the Mac installer are under [Install](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)). Your first account is never touched.

### Is this an official Anthropic tool?

No. It is an independent open-source project and is not affiliated with or endorsed by Anthropic. "Claude" is a trademark of Anthropic. Each account you sign in to remains subject to Anthropic's terms; see the [disclaimer](#disclaimer).

</details>

## Disclaimer

claude-multi-desktop is an independent open-source project. It is not affiliated with, endorsed by or supported by Anthropic. "Claude" and "Claude Desktop" are trademarks of Anthropic.

**Intended use.** The tool is built for one person who keeps a personal and a work Claude account open side by side, as described in [Who it is for](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for). Any other use, such as running other kinds of profiles, is outside its intended use and entirely at your own risk.

**Acceptable use.** Use this tool only for legitimate purposes and only with Claude accounts you are entitled to use. Do not use it:

- to abuse usage quotas, that is, to get around, farm, pool or stretch usage limits, rate limits or plan restrictions, for example by switching to another account to keep working after one has reached its limit. This project does not support such use;
- to share accounts or sign-ins with other people, or to use accounts that are not yours;
- for anything that Anthropic's Consumer Terms, Commercial Terms or Usage Policy, or your employer's rules, do not allow.

You are responsible for how you use your accounts. Anthropic may restrict or close accounts that break its terms, and the authors of this project accept no responsibility for that or for any other consequence of using it. The software is provided "as is", without warranty of any kind (see [LICENSE](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)).

## Development

`bash tests/test.sh` runs the tests in a temporary home folder with a stand-in Claude.app. They create, list, repair and remove launchers, check the icon and the plist, quit stand-in Claude processes and map fake sessions to accounts, without ever opening Claude. `tests/test_linux.sh` and `tests/test_windows.ps1` do the same on Linux and Windows. CI runs all three, together with ShellCheck. `tests/real_linux.sh` and `tests/real_windows.ps1` run in CI with the real Claude Desktop, without signing in. The demo at the top is drawn from [`demo/demo.html`](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/demo/demo.html) and rebuilt with `python3 demo/render.py`.

[Changelog](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md) · [MIT License](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)
