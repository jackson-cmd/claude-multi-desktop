# claude-multi-desktop: the full guide

The [README](../README.md) has the short version: quick start, what is different, other tools and the FAQ. This page has everything else.

**On this page:** [What it does](#what-it-does) · [Menu bar](#menu-bar) · [Sessions across accounts](#sessions-talk-across-accounts) · [What is shared](#what-is-shared-and-what-is-not) · [Commands](#commands) · [Install](#install) · [Sign-in and updates](#sign-in-and-updates) · [Icons and names](#icons-and-names) · [How it works](#how-it-works) · [Who it is for](#who-it-is-for)

## What it does

Other tools keep every account fully separate, Claude Code setup included. This one keeps the sign-ins separate and lets the accounts share the rest.

| Problem | Without it | With claude-multi-desktop |
|---|---|---|
| Only one account at a time | Opening Claude again brings the same window back, so you sign out and in to switch accounts | Each account gets its own launcher and window, and all of them stay signed in |
| Setup copied by hand | Skills, `CLAUDE.md`, memory and MCP servers set up in one account are missing in the other | Every account reads the same `~/.claude`, so you set things up once ([what is shared](#what-is-shared-and-what-is-not)) |
| Copy and paste between accounts | A session in one account cannot reach a session in another | Sessions see each other and message across accounts ([how](#sessions-talk-across-accounts)) |
| Claude does not update | Claude downloads an update, but its installer gives up ("App Still Running") while another account's window is open | `claude-multi-desktop update`, or one click in the [menu bar](#menu-bar), quits every account, installs the update and reopens the accounts |
| Usage you cannot see | Each account's limits are in its own settings window, and the figures Claude saves on disk can be a day old | The menu bar shows every account's 5-hour and weekly usage, live, with reset times |
| Login lands in the wrong window | Claude returns the browser login to one of its open windows, which may be another account's | Log in with your email and the code Claude emails you, which stays in the window you type it into ([signing in](#signing-in)) |
| Which window is which | Every window looks like the same Claude | Each launcher gets its own name, colour and icon ([icons and names](#icons-and-names)), and `status` lists every account and whether it is open |

It is one bash script you can read in five minutes. Each launcher opens the Claude.app you already have with Electron's public `--user-data-dir` flag: it makes no copy of Claude.app, re-signs nothing and runs nothing in the background, and Claude's own updates reach every account ([how it works](#how-it-works)).

## Menu bar

**Claude Multi Desktop Bar** is the app: a small item in the menu bar, such as `W 42% · P 61%`, and a Settings window. It is free and open source under the same MIT license, with no license key, trial or account. The installer puts it in `/Applications` and starts it; from the disk image you drag it there. If you installed the command with Homebrew, PyPI or curl, `claude-multi-desktop bar --install` downloads the same app from the release into `~/Applications` and opens it. You can also build it from a clone with `packaging/menubar/build.sh ~/Applications` (needs Xcode or the Command Line Tools).

- **Usage at a glance.** Each open account's weekly or 5-hour usage. With live usage on (Settings → General), the figures are current, show when each limit resets and cost none of your usage; otherwise they are what Claude Desktop last recorded, dimmed when older than three hours.
- **Switch accounts.** Click an account (or press ⌘1 to ⌘9) to bring its window forward or open it. Accounts from launchers you made by hand show up too.
- **Add an account.** **Add Account…** (⌘N) asks for a name and an icon style, makes the launcher, opens the window and notices when you have logged in.
- **Settings…** (⌘,) opens the [Settings window](#settings-window), where accounts are renamed, given another icon or colour, and removed. Hold ⌥ in the menu and each account turns into **Edit Claude NAME…**, which opens Settings on that account. Opening the app again from Finder or Spotlight opens Settings too.
- **Update in one click.** When Claude has downloaded an update, an arrow appears and the first menu item installs it for every account, as `update` does. **Check for Claude Updates** asks a running Claude to check.
- **Copy a session's name.** **Claude Code Sessions** lists the running sessions of every account; click one to copy its name and paste it into a session in another account, or ⌥-click to copy a request to take over its work ([how names work](#a-sessions-name-is-its-address)).
- **Quit** one account or all of them, **Open All Accounts**.
- **Stays in view.** The item starts at the right end of the menu bar, next to the clock. When the menu bar is full, macOS hides the items furthest left first, so other items go before this one. ⌘-drag it elsewhere and it stays there.

### Settings window

**Settings…** in the menu (⌘,) opens a window with three panes.

- **Accounts** lists every account with its icon, whether it is open and signed in, and its usage. Select one to:
  - **Open** it or bring it to the front, or **Quit** it.
  - **Rename** it: the launcher becomes `Claude NEW`; its sign-in and chats stay, as with `rename`.
  - Change its **icon**: a coloured letter, your Claude icon with a letter badge, or any picture, in one of eight colours or any colour you pick, as with `icon`.
  - See where its sign-in and chats are kept, and **Show in Finder**.
  - **Remove Account…**: the launcher goes, and with *Also delete its sign-in and chats on this Mac* ticked its folder goes too. An open account quits first. Left unticked, the account stays in the list without a launcher, and **Make a Launcher…** brings it back. Claude Code sessions are never deleted, because every account shares `~/.claude`.

  An account that has not signed in yet says how to log in ([with your email](#signing-in)). A launcher you made by hand can be swapped for one made here with **Replace with an Editable Launcher…** (the old one goes to the Trash), so its name and icon can be changed. **+** adds an account, or a launcher for the account you already use; **−** removes the selected one.
- **General**: what the menu bar shows, live usage from claude.ai, opening at login, Claude's version with **Check for Claude Updates**, and **Check and Repair** for the launchers (as `doctor --fix`).
- **About**: the version, the guide, the code and where to report a problem.

### Permissions macOS asks for

Two features ask macOS for permission the first time you use them: live usage asks for keychain access, and Check for Claude Updates asks for Accessibility. Everything else works without either. Without live usage the item reads only files on your Mac and runs the `claude-multi-desktop` script inside it; it never signs in anywhere or sends anything. `claude-multi-desktop status` prints the recorded figures in Terminal.

<details>
<summary>What each permission is for, and how to take it back</summary>

| Feature | What macOS shows | What to do | Why |
|---|---|---|---|
| **Live usage from claude.ai** (off until you turn it on in Settings → General) | *Claude Multi Desktop Bar wants to use your confidential information stored in "Claude Safe Storage" in your keychain.* | Type your Mac login password and click **Always Allow** (**Allow** asks again next time; **Deny** keeps the recorded figures) | Claude Desktop keeps each account's sign-in in that account's folder, encrypted with the key it stores in your keychain under that name. The item reads the sign-in with that key and asks claude.ai for that account's usage, the same request Claude's usage settings make, every five minutes and when you open the menu (at most once a minute). The sign-in stays in memory and is sent only to `https://claude.ai`. |
| **Check for Claude Updates** | *"Claude Multi Desktop Bar" would like to control this computer using accessibility features.* | Open System Settings → Privacy & Security → Accessibility, turn on **Claude Multi Desktop Bar**, then choose the item again | It presses Claude's own **Check for Updates…** menu item in a running Claude window for you. |

If you build the item yourself, each new build counts as a new app to macOS, so both questions come back once after every build. To take a permission back: Keychain Access → login → "Claude Safe Storage" → Access Control for the first, and the Accessibility list for the second.

</details>

## Sessions talk across accounts

Every account records its running Claude Code sessions in the same place, so a session in one account can see the sessions in another and send one a message with Claude Code's built-in `ListAgents` and `SendMessage` tools. This works in the **Code** tab of Claude Desktop (tested with Claude Code 2.1).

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

`peers` reads Claude Code's local session list, so a future Claude release may change what it can show. The **Claude Code Sessions** menu comes with the next release; `peers` and the plain-words requests work now.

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

**Shared means shared.** Memory or `CLAUDE.md` text written in one account is visible to the others. If work data must stay inside the work account, use a tool that isolates Claude Code too (see [Other tools](../README.md#other-tools)).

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
| `remove NAME --delete-data` | Also delete that account's folder (asks you to type the name; never touches your first account). Works too for an account whose launcher was removed earlier |

Launchers go to `~/Applications`; set `CMD_APPS_DIR` to put them elsewhere. If Claude.app is not in `/Applications` or `~/Applications`, set `CLAUDE_APP=/path/to/Claude.app`.

</details>

## Install

| Method | How |
|---|---|
| **Homebrew** (shortest) | `brew install jackson-cmd/tap/claude-multi-desktop`, then `claude-multi-desktop bar --install` for the [menu bar app](#menu-bar) |
| **Mac installer (.pkg)** | Download the `.pkg` from the [latest release](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest) and open it. It installs the [menu bar app](#menu-bar) **Claude Multi Desktop Bar** to `/Applications`, starts it, and installs the command to `/usr/local/bin`. |
| **Disk image (.dmg)** | Download the `.dmg` from the same release page, drag **Claude Multi Desktop Bar** to Applications and open it. You never need Terminal: its menu and Settings window add, open, quit, rename, restyle and remove accounts, install a Claude update and repair launchers. |
| **PyPI** | `uvx claude-multi-desktop add Work` runs it without installing; `pipx install claude-multi-desktop` (or `uv tool install`) installs the command; `claude-multi-desktop bar --install` adds the menu bar app |
| **Claude Code plugin** | `/plugin marketplace add jackson-cmd/claude-multi-desktop`, then `/plugin install account-handoff@multi-desktop`. It adds the hand-over skill only, not the command. |

The installer and the app are not signed with an Apple Developer ID, so macOS blocks them the first time you open them; see below. Homebrew, and the app installed with `bar --install`, need no extra step. Releases before 0.1.5 also carried a small window app, **Claude Multi Desktop**; the menu bar app does everything it did, and the installer removes it.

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

**Log in with your email, not Google.** Choose to continue with your email address, then type the code Claude emails you into that same window. Avoid **Continue with Google**: it finishes in your browser, and the browser hands the sign-in back to one of the open Claude windows, which may be another account's. The code is typed into the window it belongs to, so it never goes astray.

**You log in once.** The sign-in is saved in that account's own folder (`~/Library/Application Support/Claude-NAME`), so closing the window, restarting your Mac, updating Claude Desktop, renaming the launcher or updating claude-multi-desktop all keep it; only removing the account with its sign-in and chats deletes it. If a sign-in through the browser does land in the wrong window, quit the other Claude windows first, or tick *Close the other accounts while I log in* in **Add Account…**, which reopens them afterwards.

**Signed into the wrong account, or added one by mistake?** In Settings → Accounts select it and choose **Remove Account…** with *Also delete its sign-in and chats on this Mac* ticked (or run `claude-multi-desktop remove NAME --delete-data`). Then add it again and log in with the right email.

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

Run the same tool you installed with: `brew upgrade claude-multi-desktop`, a newer `.pkg` or `.dmg` from the [latest release](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest), `pipx upgrade claude-multi-desktop` (`uvx` always runs the latest), the same curl line, `git pull`, or `/plugin marketplace update multi-desktop` for the plugin. Launchers you already made keep working, because they only open Claude.app. If you installed with npm before, the npm package stays at 0.1.2: run `npm uninstall -g claude-multi-desktop` and install with one of the methods in [Install](#install).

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
