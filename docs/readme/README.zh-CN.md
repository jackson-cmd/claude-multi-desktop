# claude-multi-desktop

<!-- languages -->
[English](https://github.com/jackson-cmd/claude-multi-desktop#readme) | **简体中文** | [繁體中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-TW.md) | [日本語](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ja.md) | [한국어](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ko.md) | [Español](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.es.md) | [Français](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.fr.md) | [Deutsch](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.de.md) | [Português](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.pt-BR.md)
<!-- /languages -->

本页是翻译版，内容以[英文 README](https://github.com/jackson-cmd/claude-multi-desktop#readme) 为准。

**在 macOS、Windows 和 Linux 上同时运行多个 Claude Desktop 账号。** 每个窗口保持各自的登录。对于 Claude Code，你可以为每个账号单独选择。共享账号使用同一套配置，它们的会话可以互相发送消息。独立账号有自己的会话、记忆、技能和 `CLAUDE.md`。在 Mac 上，还有一个免费的菜单栏应用，可实时显示每个账号的用量，并一键为所有账号更新 Claude。

<p>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-macos.zh-cn.svg" alt="下载 macOS 版" height="32"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop-setup.cmd"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-windows.zh-cn.svg" alt="下载 Windows 版" height="32"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.deb"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-linux.zh-cn.svg" alt="下载 Linux 版" height="32"></a>
</p>

- **macOS：** 打开磁盘映像，将 **Claude Multi Desktop Bar** 拖动到“应用程序”文件夹并打开。其设置窗口会添加你的账号。
- **Windows：** 双击文件并为新账号输入名称，例如 Work。**Claude Work** 会使用自己的登录打开。
- **Linux**（Ubuntu 和 Debian）：打开 `.deb` 文件进行安装，然后运行 `claude-multi-desktop add Work`。

你需要 [Claude Desktop](https://claude.ai/download)。macOS 会在首次打开应用时询问：[该点哪里](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#if-macos-blocks-the-app-or-installer)。如果 Windows 显示 *Windows protected your PC*，点击 **More info**（更多信息），然后 **Run anyway**（仍要运行）。

每个系统一个脚本，无需安装其他内容。它不会修改 Claude。

> **非官方，仅限合法使用。** 它是为同时拥有个人和工作 Claude 账号的用户设计的（见[适用人群](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for)）。请勿用于绕过用量限额或共享账号；使用多个账号滥用用量配额的行为不受支持。详见[免责声明](#免责声明)。

[**使用手册**](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) · [网站](https://jackson-cmd.github.io/claude-multi-desktop/zh-cn/) · [完整指南](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md) · [已测试内容](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-has-been-tested) · [其他工具](#其他工具) · [常见问题](#常见问题) · [更新日志](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md)

[![tests](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml/badge.svg)](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)

<p align="center"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/demo.gif" alt="一个 75 秒的演示：claude-multi-desktop add Work 会创建一个启动器；Work 和 Personal 账号会在两个窗口中打开，各自使用自己的登录，共享一个 ~/.claude；Work 账号中某个 Claude Code 会话的名称从菜单栏复制，然后粘贴到 Personal 账号的会话中，后者会询问它之前停在哪里并接手其工作；在设置窗口中勾选一个复选框后，Work 账号会变为独立，原来的一个共享文件夹变成两个，Work 使用 ~/.claude-work，其他账号使用 ~/.claude；菜单栏应用会显示每个账号的用量，并提供一键更新 Claude 的功能；在设置窗口中为 Work 账号设置一个硬性用量限额，达到限额后窗口会提示，其 Claude Code 会话会暂停，直到从菜单栏恢复或通过快捷键重新打开。这些账号和数字仅为示例。" width="860"></p>

## 快速开始

页面顶部的下载按钮是最快捷的方式。如果要在终端中安装命令：

**macOS**

```bash
brew install jackson-cmd/tap/claude-multi-desktop
```

**Windows 10 和 11**，在 PowerShell 中运行；运行后打开一个新终端：

```powershell
irm https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.ps1 -OutFile "$env:TEMP\claude-multi-desktop.ps1"
powershell -ExecutionPolicy Bypass -File "$env:TEMP\claude-multi-desktop.ps1" install
```

**Linux**；如果后续命令未找到，请注销后重新登录：

```bash
mkdir -p ~/.local/bin
curl -fsSL https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop -o ~/.local/bin/claude-multi-desktop
chmod +x ~/.local/bin/claude-multi-desktop
```

然后，在所有系统上：

```bash
claude-multi-desktop add Work            # a launcher called "Claude Work" with its own sign-in
claude-multi-desktop open Work           # opens a second Claude window; log in with your other account's email
claude-multi-desktop add Main --default  # a launcher for the account you already use
```

现在，**Claude Work** 和 **Claude Main** 会和你的其他应用一起出现：在 Mac 上是 Spotlight 和 Launchpad（启动台），在 Windows 上是开始菜单，在 Linux 上是应用程序菜单。点击你想要的账号即可，两个窗口会同时保持打开。当另一个账号窗口已打开时，普通的 Claude 图标只会将该窗口调至前台，因此请使用 **Claude Main** 来打开你的第一个账号。每个账号都会在自己的窗口中登录一次，之后保持登录状态。请使用邮箱地址登录，而非 Continue with Google。Claude 会发送一封包含链接的邮件：在手机上打开该链接，然后将页面显示的代码输入到对应账号的窗口中。如果在电脑上点击该链接或使用 Google 登录，可能会跳转到另一个账号的窗口。

新手？在 Mac 上，[用户手册](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) 会从安装到添加第二个账号，再到日常使用，逐步讲解并配有图示。其他系统的差异请见 [Windows 和 Linux](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux)。

更喜欢点击而非输入？在 Mac 上，`claude-multi-desktop bar --install` 会添加[菜单栏应用](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar)，其设置窗口可添加、重命名、重新设置样式并删除账号。没有 Homebrew？[下载磁盘映像](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg) 并将应用拖动到“应用程序”，或查看[安装](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)了解其他方式：Mac 安装包（也会添加命令）、PyPI 以及 Claude Code 插件。

## 为什么它与众不同

其他大多数工具会替你选择。这里的登录始终是独立的，每个账号通过一个复选框决定其 Claude Code 是共享还是独立。

- **共享：所有账号使用同一套 Claude Code 配置。**这是默认设置。在一个账号中设置的技能、`CLAUDE.md`、记忆和 MCP 服务器会在所有账号中生效，因为所有账号都读取同一个 `~/.claude`。[共享了什么 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-is-shared-and-what-is-not)
- **独立：每个账号拥有自己的 Claude Code 配置。**勾选复选框后，该账号将拥有自己的会话、记忆、技能、`CLAUDE.md`、设置和 MCP 服务器，之后其工作内容仅保留在该账号中。之前的会话会一并迁移，且你可以随时切换回共享模式。[如何操作 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **会话可在共享账号间通信。**会话的名称即其地址：复制一个账号中 Claude Code 会话的名称，提供给另一个账号的会话，后者即可通过 Claude Code 内置的 `ListAgents` 和 `SendMessage` 工具与其通信，例如接管其工作。[如何操作 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address)
- **macOS 上的免费菜单栏应用。**实时显示每个账号的 5 小时和每周用量限额及重置时间；切换账号；一键为所有账号安装已下载的 Claude 更新；设置窗口可重命名、重新排版、重新排序或删除账号。无需许可证密钥、试用或账号。[菜单栏 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar)
- **Claude 保持原样运行。**每个启动器都会通过 Electron 公开的 `--user-data-dir` 标志打开你已有的 Claude：不会复制 Claude、不会重新签名，也不会在后台运行任何内容，且 Claude 自身的更新会同步到所有账号。[工作原理 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#how-it-works)

## 你可以做什么

菜单栏应用及其设置窗口仅适用于 macOS。命令在所有系统上都可用，`update` 和 `bar` 除外。

| 你想要 | 从这里开始 | 指南 |
|---|---|---|
| 在单独窗口中打开另一个账号 | `claude-multi-desktop add Work` | [命令](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| 在菜单栏查看每个账号的用量并切换账号 | Claude Multi Desktop Bar | [菜单栏](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| 将任务交给另一个账号的 Claude Code 会话 | 复制其名称（菜单栏或 `claude-multi-desktop peers`），然后请求 Claude Code | [跨账号会话](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address) |
| 选择某个账号是共享 Claude Code 配置还是保持独立 | 设置窗口 → Accounts → Claude Code，或 `claude-multi-desktop separate Work` / `share Work` | [独立账号](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate) |
| 在多个账号打开时安装 Claude 更新 | `claude-multi-desktop update` | [更新 Claude](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#updating-claude-desktop) |
| 在账号用量即将用尽时获得警告，或在设定的用量限额时暂停其 Claude Code 会话 | 设置窗口 → Accounts → Usage limits | [用量限额](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#usage-limits) |
| 从任意应用打开菜单栏菜单 | 设置窗口 → General → Shortcut | [菜单栏](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| 查看已打开的账号及其记录的用量 | `claude-multi-desktop status` | [命令](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| 为每个启动器设置专属图标和名称，或稍后修改 | 设置窗口 → Accounts，或 `claude-multi-desktop add Work --icon claude` | [图标和名称](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#icons-and-names) |
| 全部操作无需终端 | 菜单栏应用（安装包、磁盘映像或 `bar --install`） | [安装](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) |
| 修复 Claude.app 移动后损坏的启动器 | `claude-multi-desktop doctor --fix` | [命令](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| 删除某个账号，或误登录的账号 | 设置窗口 → Accounts → Remove Account…，或 `claude-multi-desktop remove Work --delete-data` | [命令](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |

## 最近更新

- **0.2.0** · **Windows 和 Linux**：相同的命令，每个账号都在开始菜单或应用程序菜单中。[Windows 和 Linux →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux)
- **0.1.8** · **每个账号可选共享或独立**：在设置窗口（Settings）→ 账号（Accounts）中的复选框可为账号提供独立的会话、记忆、技能、`CLAUDE.md` 和 MCP 服务器，基于你的配置副本。取消勾选即可恢复共享。[独立账号 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **0.1.7** · **检测 Claude Code 需要重新登录的时机**：当 claude.ai 停止向账号的 Claude Code 提供令牌时，菜单栏应用会变红，提示是否需要重新登录或批准 Claude，并在你完成登录后打开新的 Code 会话。因更新而被 Claude 关闭的账号会自动重新打开。[登录 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#when-claude-code-asks-you-to-sign-in-again)

每个版本都在 [更新日志](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md) 中。

## 其他工具

多个免费工具都能同时运行多个 Claude Desktop 账号。它们提供的功能各不相同，适合你的取决于你希望共享哪些内容。

| 工具 | 方案 | 适合你的情况 | 缺点 |
|---|---|---|---|
| **claude-multi-desktop**（本工具） | 一套适用于 macOS、Windows 和 Linux 的脚本，macOS 上还有免费的菜单栏应用；各账号独立登录；每个账号可以共享一个 `~/.claude` 文件夹，也可以使用自己的 | 你希望为每个账号选择是共享 Claude Code 配置（会话可跨账号发送消息）还是独立配置，并且在 Mac 上免费获得实时用量显示和菜单栏一键更新 | 打开的窗口会显示常规的 Claude 图标；在 Mac 上更新 Claude 时会短暂关闭所有账号窗口（它们会自动重新打开）；实时用量读取每个账号已保存的登录信息，因此 macOS 会一次性请求访问钥匙串 |
| [claude-multiprofile](https://github.com/jmdarre-v/claude-multiprofile) | npm 工具；Desktop 和 Claude Code 配置文件独立，提供 `doctor` 命令 | 你希望从一开始就让每个账号完全隔离，包括 Claude Code | 需要 Node.js；添加到一个配置文件的技能需要复制或链接到其他配置文件 |
| [claude-fix](https://github.com/sarhej/claude-fix) | 通过 Homebrew 安装的 shell 脚本，提供独立的启动器和可选的登录路由器 | 你希望通过 Homebrew 安装独立的启动器 | 打开的窗口在 Dock 中显示常规的 Claude 图标；如果路由器未开启，登录链接可能会进入错误的窗口 |
| [Duplex](https://github.com/bnimit/duplex) | 适用于任意 Electron 应用的 SwiftUI 应用 | 你希望有图形界面，并且也能用于其他 Electron 应用 | 仅第一个副本免费，更多需要 $9 许可证；每个副本在你的 Mac 上重新签名，并使用固定密钥而非 macOS 钥匙串保存登录信息 |
| [claude-desktop-twins](https://github.com/dakiquang/claude-desktop-twins) | 通过 Homebrew 安装的 Bash CLI，为每个账号构建一个重新签名的 Claude.app 副本，每个副本有自己的 bundle id；另外提供付费菜单栏应用（Premium） | 你希望每个账号都作为独立的 Mac 应用，拥有自己的 Dock 图标、Cmd-Tab 条目和通知 | 在免费 CLI 中，副本不会自动更新，因此 Claude 更新后需要重新构建每个副本；副本中无法使用通行密钥；菜单栏、各账号用量显示和一键更新功能在 Premium 版（$9.99）中，其用量刷新会通过 Claude Code 并消耗少量用量限额 |
| [claude-desktop-clone](https://github.com/vodongha/claude-desktop-clone) | Windows 上的 PowerShell；配置文件默认共享 Claude Code | 你只使用 Windows | Cowork 同一时间只能在一个配置文件中运行 |

## 常见问题

<details>
<summary>同时使用两个 Claude 账号、共享技能和 <code>CLAUDE.md</code>、跨账号会话、终端、Dock 图标、启动器损坏、卸载，以及这是否是官方工具</summary>

### 如何同时使用两个 Claude 账号？

运行 `claude-multi-desktop add Work`，打开 **Claude Work** 并用第二个账号的邮箱地址登录。在手机上打开邮件中的链接，将显示的代码输入到 Claude Work 窗口中。第一个账号会继续在自己的窗口中运行，两个窗口可以同时保持打开状态。

### 如何在 Windows 上同时运行两个 Claude Desktop 账号？

在 PowerShell 中运行[安装命令](#快速开始)，打开新终端并运行 `claude-multi-desktop add Work`。Claude Work 会出现在开始菜单中，并在自己的窗口中以独立登录的方式打开。它支持 Windows 10 和 11。菜单栏应用、实时用量显示和一键更新仅限 macOS。[分步指南](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-windows.html)

### 如何在 Linux 上运行两个 Claude Desktop 账号？

在终端中运行 [安装命令](#快速开始)，然后执行 `claude-multi-desktop add Work`。Claude Work 会出现在应用程序菜单中，并在自己的窗口中以独立登录的方式打开。它在 Ubuntu 22.04 和 24.04 上通过 Anthropic 的包安装的 Claude Desktop 进行了测试。菜单栏应用、实时用量显示和一键更新仅限 macOS。[分步指南](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-linux.html)

### 为什么再次打开 Claude 只会回到同一个窗口？

Claude Desktop 每个数据文件夹只允许运行一个实例。本工具的启动器会用不同的数据文件夹启动 Claude，因此会打开第二个独立的窗口。

### 我的 Claude Code 技能、`CLAUDE.md` 和 MCP 服务器是否在每个账号中都能用？

是的。每个账号都会读取同一个 `~/.claude` 文件夹，因此这些内容在所有账号中都可用，且在某个账号中进行的更改会在下次启动会话时同步到其他账号。例外情况是你[保持独立](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)的账号。

### 能否让两个账号的 Claude Code 会话和记忆保持独立？

可以。在 设置窗口 → Accounts 中，勾选 **Keep sessions and setup separate from my other accounts**，或者运行 `claude-multi-desktop separate Work`。这样该账号将拥有自己的会话、记忆、技能、`CLAUDE.md`、设置和 MCP 服务器。取消勾选，或者运行 `share Work`，即可恢复共享。[详情](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)

### 不同 Claude 账号中的 Claude Code 会话可以互相沟通吗？

是的，只要两个账号共享 Claude Code。会话的名称就是它的地址：复制一个账号中某个会话的名称（从菜单栏或 `claude-multi-desktop peers` 获取），然后让另一个账号中的会话向它发送消息或接管其工作。这会使用 Claude Code 的 `ListAgents` 和 `SendMessage` 工具，回复会自动返回。详见 [跨账号会话通信](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#sessions-talk-across-accounts)。

### 我需要用到 Terminal 吗？

在 Mac 上，不需要。菜单栏应用（在 Mac 安装包和磁盘映像中，见 [安装](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)）会添加一个带有名称和图标样式的账号并打开其窗口；其设置窗口可重命名该账号、更改其图标和颜色，或删除它。命令行也能完成相同操作，还能让你用脚本实现。在 Windows 和 Linux 上，你可以用一条命令添加账号，然后从菜单中打开它。

### 为什么打开的窗口显示的是普通的 Claude 图标？

自定义图标属于启动器。窗口打开后，Dock 或任务栏中的图标和名称由 Claude 提供，而本工具不会修改 Claude。请从各自的启动器启动账号，这些启动器都有自己的图标。

### 启动器无法打开。发生了什么？

启动器会记住你创建它时 Claude.app 所在的位置。如果你移动了 Claude.app 或将其重新安装到其他位置，`list` 会将该启动器显示为 `broken`，而 `claude-multi-desktop doctor --fix` 会将其指向新的位置。登录和聊天记录不会受到影响。

### 这会修改、复制或重新签名 Claude 吗？

不会。启动器只是用一个公开的 Electron 参数打开你已有的 Claude，不会对其进行任何修改。每个账号都能正常接收 Claude 自身的更新。

### 如何删除账号或卸载？

在菜单栏应用中，打开 Settings → Accounts（设置 → 账号），选择账号并点击 **Remove Account…**（删除账号…）；勾选 *Also delete its sign-in and chats on this Mac*（同时删除此 Mac 上的登录和聊天记录）可移除误登录的账号。在 Terminal（终端）中，`claude-multi-desktop remove Work` 会删除启动器，而 `remove Work --delete-data` 还会删除该账号的文件夹。要卸载工具，请先删除所有启动器，然后以安装时的方式删除命令（例如 `brew uninstall claude-multi-desktop`；Mac 安装包的卸载步骤见 [Install](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)）。你的第一个账号不会被影响。

### 这是官方的 Anthropic 工具吗？

不是。这是一个独立的开源项目，与 Anthropic 无关联，也未获得其认可。“Claude”是 Anthropic 的商标。你登录的每个账号仍需遵守 Anthropic 的条款；详见 [免责声明](#免责声明)。

</details>

## 免责声明

claude-multi-desktop 是一个独立的开源项目。它与 Anthropic 无关联，未获其认可或支持。“Claude”和“Claude Desktop”是 Anthropic 的商标。

**预期用途。** 该工具旨在供单个用户同时打开个人和工作 Claude 账号，具体用法见 [适用人群](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for)。其他用法（例如运行其他类型的配置文件）超出其预期用途，需自行承担风险。

**可接受的用法。** 仅将此工具用于合法用途，并且仅用于你有权使用的 Claude 账号。请勿用于：

- 滥用用量限额，即绕过、刷取、池化或拉伸用量限额、速率限制或套餐限制，例如在一个账号达到限额后切换到另一个账号继续使用。本项目不支持此类用法；
- 与他人共享账号或登录，或使用不属于你的账号；
- 从事 Anthropic 的《消费者条款》、《商业条款》或《使用政策》，或你的雇主规则所禁止的任何行为。

你需对自己的账号使用方式负责。Anthropic 可能会限制或关闭违反其条款的账号，本项目的作者对因此产生的任何后果概不负责。软件按“原样”提供，不附带任何形式的担保（见 [LICENSE](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)）。

## 开发

`bash tests/test.sh` 在临时主目录中使用占位 Claude.app 运行测试。这些测试会创建、列出、修复和删除启动器，检查图标和 plist，退出占位 Claude 进程，并将虚假会话映射到账号，但不会打开 Claude。`tests/test_linux.sh` 和 `tests/test_windows.ps1` 在 Linux 和 Windows 上执行相同的操作。CI 会运行这三个测试，并一起运行 ShellCheck。`tests/real_linux.sh` 和 `tests/real_windows.ps1` 在 CI 中使用真实的 Claude Desktop 运行，但不会登录。顶部的演示内容来自 [`demo/demo.html`](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/demo/demo.html)，并通过 `python3 demo/render.py` 重新构建。

[更新日志](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md) · [MIT 许可证](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)
