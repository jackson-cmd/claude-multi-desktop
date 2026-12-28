# How to use claude-multi-desktop

This manual walks you through it from the first install to everyday use, one task at a time. Each section stands on its own, so skip to the one you need. The [full guide](guide.md) has every option, command and detail.

This manual is for the Mac app. On Windows and Linux you use the same commands without the app: see [Windows and Linux](guide.md#windows-and-linux).

The pictures show example accounts called Work, Personal and Main; yours carry the names you give them.

**Contents**

1. [Before you start](#before-you-start)
2. [Install the app](#install-the-app)
3. [Add your second account](#add-your-second-account)
4. [Log in once, with your email](#log-in-once-with-your-email)
5. [Keep a launcher for your first account](#keep-a-launcher-for-your-first-account)
6. [Switch between accounts](#switch-between-accounts)
7. [Read the usage in the menu bar](#read-the-usage-in-the-menu-bar)
8. [Hand work to a session in another account](#hand-work-to-a-session-in-another-account)
9. [Keep an account separate](#keep-an-account-separate)
10. [Get a warning before an account runs out](#get-a-warning-before-an-account-runs-out)
11. [Update Claude for every account](#update-claude-for-every-account)
12. [Keep the app up to date](#keep-the-app-up-to-date)
13. [Rename, reorder, restyle or remove an account](#rename-reorder-restyle-or-remove-an-account)
14. [Uninstall](#uninstall)
15. [If something goes wrong](#if-something-goes-wrong)

## Before you start

You need:

- A Mac with macOS 12 or later.
- [Claude Desktop](https://claude.ai/download) in your Applications folder, signed in to the account you already use.
- The email address of each other account you want to open. You log in to each one once.

Nothing in Claude.app is changed. Each account gets a small launcher that opens the same Claude.app with a folder of its own for the sign-in and chats, so Claude's own updates keep reaching every account.

## Install the app

The app is **Claude Multi Desktop Bar**, a small item in the menu bar with a Settings window. Pick one way to install it.

- **Disk image, no Terminal.** [Download the disk image](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg), open it, drag **Claude Multi Desktop Bar** to Applications and double-click it there.
- **Mac installer.** [Download the installer](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.pkg) and open it. It installs the app and the `claude-multi-desktop` command, and starts the app.
- **Homebrew.** If you use Terminal, run:

```bash
brew install jackson-cmd/tap/claude-multi-desktop
claude-multi-desktop bar --install
```

The first time you open the app from the disk image or the installer, macOS says it could not verify that the app is free of malware, because the app is not signed with a paid Apple developer certificate. Allow it once: click **Done**, open **System Settings**, go to **Privacy & Security**, scroll to **Security** and click **Open Anyway**. On macOS 14 and earlier, right-click the app and choose **Open** instead. Homebrew needs no extra step.

When the app is running, its item sits at the right end of the menu bar, next to the clock. Click it to open the menu. Its Settings window opens with **Settings…** in the menu or ⌘, (Command-comma).

## Add your second account

1. Click the menu bar item and choose **Add Account…** (⌘N).
2. Type a name for the account, such as `Work` or `Personal`. The launcher will be called **Claude Work**.
3. Choose an icon style: a coloured letter, or your Claude icon with a letter badge.
4. If other Claude windows are open, you can tick **Close the other accounts while I log in**. They open again once you have logged in.
5. Click **Add and Open**. A new Claude window opens for the new account.

The launcher goes to the Applications folder in your home folder, where Spotlight, Launchpad and the Dock find it.

In Terminal, the same takes two commands:

```bash
claude-multi-desktop add Work
claude-multi-desktop open Work
```

![Terminal after claude-multi-desktop add Work: it made Claude Work.app in ~/Applications and the account folder Claude-Work](../site/assets/manual/add-account-terminal.png)

## Log in once, with your email

The new window is not signed in yet. Log in to it like this:

1. Choose to continue with your **email address**, not with Google.
2. Type the email address of the account that belongs in this window.
3. Claude emails you a link, not a code. Open the email on your phone, copy the link and paste it into the browser's address bar.
4. That page shows a code. Type it into **this same window**.

Do not click the link on your Mac, and do not use **Continue with Google**. Both finish outside this window. macOS then hands the sign-in to whichever Claude window it picks, which may be another account's.

You log in once. The sign-in is kept in this account's own folder, so closing the window, restarting your Mac and updating Claude all keep it. The menu bar app notices when you have logged in.

![Two Claude windows side by side: one signed in to the Work account and one to the Personal account, both reading the same ~/.claude](../site/assets/manual/two-windows.png)

## Keep a launcher for your first account

While another account is open, the normal Claude icon in the Dock only brings an open window forward; it cannot tell which account you mean. Give your first account a launcher too, so it opens the same way as the others:

- In the app: **Settings…**, then the **Accounts** pane, then **+** and **Launcher for the Account You Already Use…**. Name it, for example `Main`.
- In Terminal: `claude-multi-desktop add Main --default`

From now on, open each account with its own launcher, such as **Claude Main** and **Claude Work**.

## Switch between accounts

Every account can stay open at the same time, each in its own window. To get to one:

- Click the account's name in the menu, or press ⌘1 to ⌘9 while the menu is open. An open account comes to the front; a closed one opens. The accounts are numbered in the order of the list in **Settings…**, **Accounts**; [drag them there](#rename-reorder-restyle-or-remove-an-account) to change it.
- Open its launcher from Spotlight, Launchpad or the Dock. To keep a launcher in the Dock, drag it there from the Applications folder in your home folder.
- **Open All Accounts** in the menu opens every account at once.

To open the menu from any app without reaching for the mouse, record a shortcut: **Settings…**, **General**, then click **Record Shortcut** next to *Shortcut* and press the keys, such as ⌃⌥C (Control-Option-C).

## Read the usage in the menu bar

The menu bar item shows each open account's usage of its plan, such as `W 42% · P 61%`: the first letter of each account and the share of its limit it has used. An arrow (↑) means a Claude update is waiting, and ⏸ means some Claude Code sessions are paused.

Open the menu to see each account's 5-hour and weekly usage and when each limit resets.

![The menu: an update waiting, each account with its 5-hour and weekly usage and reset times, and the menu items below](../site/assets/manual/menu-usage.png)

The figures come from what Claude Desktop last saved, which can be hours old. For current figures, turn on live usage:

1. Open **Settings…**, then **General**, and tick **Ask claude.ai for live usage**.
2. macOS asks for permission to use "Claude Safe Storage" in your keychain. Type your Mac login password and click **Always Allow**.

**Always Allow** matters: **Allow** asks again next time. After that you are not asked again, also not after the app updates, unless a release says otherwise. Reading the usage this way costs none of your usage.

## Hand work to a session in another account

Claude Code sessions in different accounts can message each other, because the accounts share one Claude Code setup. (To keep one apart, see [Keep an account separate](#keep-an-account-separate).) A session's name, its title in the Claude sidebar, is its address. Rename a session in the sidebar to give it a short name.

To let a session in one account take over the work of a session in another:

1. Click the menu bar item, open **Claude Code Sessions** and click the session whose work you want to move. Its name is copied.

![Claude Code Sessions lists the running sessions of each account; clicking blog redesign copies its name](../site/assets/manual/copy-session-name.png)

2. In the other account's window, paste the name into a session with a request in plain words, such as *Take over from blog redesign: ask it where it stopped, then continue.* (⌥-click in step 1, Option-click, copies this whole request for you.)

![The Personal account's session with the request typed into its message box](../site/assets/manual/paste-request.png)

3. Send it. Claude Code sends the message, the other session answers where it stopped, and the answer comes back by itself.

![The Work session answers and stops; the Personal session gets the reply and carries on with the footer](../site/assets/manual/take-over.png)

Both sessions have to be running in their windows. Other requests work the same way, such as *Send release notes the plan above* or *List the other Claude sessions running on this Mac*. In Terminal, `claude-multi-desktop peers` lists the running sessions with their accounts.

## Keep an account separate

The accounts share Claude Code's sessions, memory, skills and `CLAUDE.md`. To give one account its own, for example so that work data stays in the work account:

1. Open **Settings…**, then **Accounts**, and select the account.
2. Under *Claude Code*, tick **Keep sessions and setup separate from my other accounts**.

![Settings, Accounts pane: Claude Work selected, with Keep sessions and setup separate from my other accounts ticked](../site/assets/manual/keep-separate.png)

3. Choose whether it starts with a copy of your setup, then click **Make Separate**. If the account is open, it quits and opens again.

![Claude Work now reads its own ~/.claude-work, and the other accounts share ~/.claude](../site/assets/manual/separate-accounts.png)

Its earlier sessions are still there. Sessions in other accounts no longer list or message them. Untick the box to share again.

## Get a warning before an account runs out

Each account can warn you at a share of its limit you choose, and can pause its Claude Code sessions at a hard limit. Both are off until you turn them on.

1. Open **Settings…**, then **Accounts**, and select the account.
2. Under *Usage limits*, tick **Warn me at** and choose a share, such as 80%.
3. To also stop its Claude Code sessions from sending requests, tick **Hard limit at** and choose a share, such as 95%.

![Settings, Accounts pane: Claude Work selected, with a warning at 80% and a hard limit at 95%](../site/assets/manual/usage-limits.png)

When the account reaches the hard limit, a window says so and its Claude Code sessions are paused. A command a session had already started finishes first. Claude Desktop and its chats keep running.

![The window shown at the hard limit: Claude Work reached 95% of its weekly limit, with Keep Paused, Resume Now and Settings](../site/assets/manual/limit-reached.png)

To let the sessions carry on, choose **Resume Now** in that window, or **Resume Claude Work's Paused Sessions** at the top of the menu. Tick **Resume them when usage is below the limit again** to have them carry on by themselves once the limit resets.

![The menu with Resume Claude Work's Paused Sessions at the top](../site/assets/manual/resume-sessions.png)

Limits go by the usage the menu shows, so turn on live usage for limits you rely on.

## Update Claude for every account

All accounts run the same Claude.app, so one update covers them all. Claude installs a downloaded update only when no other Claude window is open, which never happens while several accounts are open, so let the app do it:

1. When Claude has downloaded an update, the menu bar item shows an arrow (↑).
2. Open the menu and choose **Update Claude to … and reopen accounts**.

It checks the update is signed by the same developer as your Claude.app, quits every account, installs the update and opens the accounts again. In Terminal, `claude-multi-desktop update` does the same. Launchers never need remaking.

## Keep the app up to date

The app checks GitHub once a day. When there is a new version, a window shows what is new with **Install Update**, **Remind Me Later** and **Skip This Version**. Install Update downloads it, checks it against the checksum GitHub lists, replaces the app and opens it again.

In **Settings…**, **General**, you can turn the daily check off, or tick **Download and install updates automatically** to have updates go in when the app next quits. **Check Now** looks at once.

If you installed with Homebrew, `brew upgrade claude-multi-desktop` updates the command.

## Rename, reorder, restyle or remove an account

Open **Settings…**, then **Accounts**, and select the account.

- **Rename** gives the launcher a new name. Its sign-in and chats stay.
- **Drag** an account up or down in the list to change its place in the menu and in the menu bar, and so its ⌘ number. Right-click it for **Move Up** and **Move Down**.
- *Icon* changes the style, the colour or the picture.
- **Remove Account…** deletes the launcher. Tick **Also delete its sign-in and chats on this Mac** to delete the account's folder too; leave it unticked to keep them, and **Make a Launcher…** brings the account back later. Claude Code sessions in the shared `~/.claude` are never deleted; an account you kept separate has its own, and the tick deletes those too.

**Logged in to the wrong account?** Remove the account with **Also delete its sign-in and chats on this Mac** ticked, then add it again and log in with the right email.

## Uninstall

1. Remove the accounts you added, as above, with or without their sign-ins and chats.
2. In **Settings…**, **General**, click **Uninstall…**. The app goes to the Trash with its settings and its login item.

If you installed the command with Homebrew, run `brew uninstall claude-multi-desktop`. For the Mac installer, see [uninstalling the .pkg](guide.md#install). Claude Desktop and your first account are never touched.

## If something goes wrong

| What happens | What to do |
|---|---|
| The menu bar item is not there | The menu bar may be full: macOS hides items that do not fit. Quit an item you do not need, or hold ⌘ and drag this one to another place. Opening the app again from Applications opens its Settings window. |
| macOS says the app cannot be checked for malware | Allow it once with **Open Anyway** in System Settings, Privacy & Security, as in [Install the app](#install-the-app). |
| Opening Claude brings back the same window | Open the account with its launcher, such as **Claude Work**, not the normal Claude icon. |
| A login landed in another account's window | Open the emailed link on your phone and type the code it shows; do not use Google. To sign in on the Mac instead, tick **Close the other accounts while I log in** in Add Account. |
| Claude keeps asking you to sign in again, though chats work, and the menu bar item shows a red **!** | claude.ai no longer gives Claude Code a token for that sign-in. Choose **Sign In Again to Claude NAME for Claude Code…** in the menu and sign in as above; if a new Code session asks you to approve Claude, click **Approve**. More in the [guide](guide.md#when-claude-code-asks-you-to-sign-in-again). |
| The keychain asks for your password again and again | Click **Always Allow**, not **Allow**. |
| **Check for Claude Updates** does nothing | Turn on **Claude Multi Desktop Bar** in System Settings, Privacy & Security, Accessibility, then choose it again. |
| Claude's own updater says "App Still Running" | Use **Update Claude to … and reopen accounts** in the menu instead. |
| A launcher stopped opening after Claude.app moved | **Settings…**, **General**, **Check and Repair**, or `claude-multi-desktop doctor --fix` in Terminal. |
| The usage figures look old or dimmed | Turn on live usage, as in [Read the usage in the menu bar](#read-the-usage-in-the-menu-bar). |
| Something else | **Settings…**, **About**, **Report a Problem**. It copies versions and counts, no names or sign-ins, for you to paste into the report. |

For everything this manual leaves out, see the [full guide](guide.md) and the [FAQ](../README.md#faq).
