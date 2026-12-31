# claude-multi-desktop

<!-- languages -->
[English](https://github.com/jackson-cmd/claude-multi-desktop#readme) | [简体中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-CN.md) | **繁體中文** | [日本語](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ja.md) | [한국어](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ko.md) | [Español](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.es.md) | [Français](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.fr.md) | [Deutsch](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.de.md) | [Português](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.pt-BR.md)
<!-- /languages -->

此頁面是翻譯版本。[英文 README](https://github.com/jackson-cmd/claude-multi-desktop#readme) 為參考依據。

**在 macOS、Windows 和 Linux 上同時執行多個 Claude Desktop 帳號。** 每個視窗都保持各自的登入。針對 Claude Code，你可以為每個帳號選擇。共用的帳號會使用同一組 Claude Code 設定，且它們的工作階段可以互相傳送訊息。獨立的帳號則有自己的工作階段、記憶、技能和 `CLAUDE.md`。在 Mac 上，還有一個免費的選單列 App，能即時顯示每個帳號的用量，並可一鍵為所有帳號更新 Claude。

<p>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-macos.zh-tw.svg" alt="下載 macOS 版" height="32"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop-setup.cmd"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-windows.zh-tw.svg" alt="下載 Windows 版" height="32"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.deb"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-linux.zh-tw.svg" alt="下載 Linux 版" height="32"></a>
</p>

- **macOS：** 開啟磁碟映像檔，將 **Claude Multi Desktop Bar** 拖移到「應用程式」後開啟。其設定視窗可新增你的帳號。
- **Windows：** 連點兩下檔案並輸入新帳號的名稱，例如 Work。**Claude Work** 會以自己的登入開啟。
- **Linux** (Ubuntu 和 Debian)：開啟 `.deb` 檔案安裝後，執行 `claude-multi-desktop add Work`。

你需要 [Claude Desktop](https://claude.ai/download)。macOS 會先詢問是否開啟 App：[點選位置](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#if-macos-blocks-the-app-or-installer)。如果 Windows 顯示 *Windows protected your PC*，請點選 **More info**，再點 **Run anyway**。

每個系統各一個腳本，無需安裝其他東西。它絕不會修改 Claude。

> **非官方，僅供合法使用。** 它是為個人同時擁有個人和工作用的 Claude 帳號所設計（請參閱[適用對象](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for)）。請勿用於繞過用量上限或共用帳號；使用多個帳號來濫用用量配額的行為不受支援。請參閱[免責聲明](#免責聲明)。

[**使用手冊：如何使用**](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) · [網站](https://jackson-cmd.github.io/claude-multi-desktop/zh-tw/) · [完整指南](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md) · [已測試的內容](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-has-been-tested) · [其他工具](#其他工具) · [常見問題](#常見問題) · [版本記錄](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md)

[![tests](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml/badge.svg)](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)

<p align="center"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/demo.gif" alt="75 秒的示範：claude-multi-desktop add Work 會建立一個啟動器；Work 和 Personal 這兩個帳號會在各自的視窗中開啟，各自以自己的登入狀態運行，共用一個 ~/.claude 目錄；Work 帳號中某個 Claude Code 工作階段的名稱從選單列複製，然後貼到 Personal 帳號的工作階段中，後者會詢問它之前停在哪裡，並接手繼續工作；接著在設定視窗中勾選一個選項，即可讓 Work 帳號保持獨立，於是原本共用的資料夾變成兩個，Work 使用 ~/.claude-work，其他帳號則繼續使用 ~/.claude；選單列 App 會顯示每個帳號的用量，並提供一鍵更新 Claude 的功能；在設定視窗中為 Work 帳號設定用量上限，達到上限後會顯示視窗提示，其 Claude Code 工作階段會暫停，直到從選單列恢復或用快捷鍵重新開啟。這些帳號和數字僅為示範用例。" width="860"></p>

## 快速開始

最快的方式是點選頁面上方的下載按鈕。如果要改在終端機中安裝指令，請：

**macOS**

```bash
brew install jackson-cmd/tap/claude-multi-desktop
```

**Windows 10 和 11**，在 PowerShell 中執行；之後請開啟新的終端機：

```powershell
irm https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.ps1 -OutFile "$env:TEMP\claude-multi-desktop.ps1"
powershell -ExecutionPolicy Bypass -File "$env:TEMP\claude-multi-desktop.ps1" install
```

**Linux**；如果之後找不到指令，請登出後再登入：

```bash
mkdir -p ~/.local/bin
curl -fsSL https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop -o ~/.local/bin/claude-multi-desktop
chmod +x ~/.local/bin/claude-multi-desktop
```

接著，在所有系統上：

```bash
claude-multi-desktop add Work            # a launcher called "Claude Work" with its own sign-in
claude-multi-desktop open Work           # opens a second Claude window; log in with your other account's email
claude-multi-desktop add Main --default  # a launcher for the account you already use
```

現在你的 **Claude Work** 和 **Claude Main** 就會和其他應用程式一起出現：在 Mac 的 Spotlight 和 Launchpad 中，在 Windows 的開始功能表 (Start menu) 中，以及在 Linux 的應用程式選單中。點擊你想使用的任何帳號；兩個視窗可以並排開啟。當另一個帳號已開啟時，一般的 Claude 圖示只會將該視窗移至最前方，因此請使用 **Claude Main** 來開啟你的第一個帳號。每個帳號在各自的視窗中登入一次後，之後就會保持登入狀態。請使用你的電子郵件地址登入，不要使用 Continue with Google。Claude 會發送一封電子郵件連結：請在手機上開啟該連結，並將頁面顯示的代碼輸入到該帳號的視窗中。如果在這台電腦上點擊，該連結或 Google 登入可能會跳轉到另一個帳號的視窗中。

新手上路？在 Mac 上，[使用手冊](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) 會從安裝到新增第二個帳號，以及日常使用的步驟逐一說明，並附有圖片。其他系統的差異請見 [Windows 和 Linux](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux)。

寧願點選而非輸入？在 Mac 上，`claude-multi-desktop bar --install` 會新增 [選單列 App](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar)，其設定視窗可新增、重新命名、重新設定樣式及刪除帳號。沒有 Homebrew？[下載磁碟映像檔](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg) 並將 App 拖曳到「應用程式」，或參閱 [安裝](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) 了解其他方式：Mac 安裝程式（也會新增指令）、PyPI 及 Claude Code 外掛。

## 為何與眾不同

大多數其他工具會替你決定這一點。在這裡，每個登入都是獨立的，而每個帳號都有一個勾選方塊，可決定其 Claude Code 設定是共用還是獨立。

- **共用：所有帳號共用一組 Claude Code 設定。** 這是預設值。在某個帳號中設定的技能、`CLAUDE.md`、記憶和 MCP 伺服器，所有帳號都能使用，因為每個帳號都會讀取同一個 `~/.claude`。[共用的內容 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-is-shared-and-what-is-not)
- **獨立：每個帳號擁有自己的 Claude Code 設定。** 勾選方塊後，該帳號會擁有自己的工作階段、記憶、技能、`CLAUDE.md`、設定和 MCP 伺服器，之後該帳號的工作內容就只會留在該帳號中。之前的工作階段會一併帶入，而且你隨時可以切換回共用模式。[操作方式 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **工作階段可在共用帳號間溝通。** 工作階段的名稱就是它的位址：複製某個帳號中 Claude Code 工作階段的名稱，提供給另一個帳號的工作階段，該工作階段就能透過 Claude Code 內建的 `ListAgents` 和 `SendMessage` 工具與它溝通，例如接手其工作。[操作方式 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address)
- **macOS 上免費提供選單列 App。** 即時顯示每個帳號的 5 小時和每週用量及重置時間；切換帳號；一鍵為所有帳號安裝已下載的 Claude 更新；並提供設定視窗，可重新命名、重新排列、變更樣式或刪除帳號。無需授權金鑰、試用或帳號。[選單列 App →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar)
- **Claude 保持原樣運行。** 每個啟動器都會以 Electron 的公開 `--user-data-dir` 旗標開啟你現有的 Claude：不複製 Claude、不重新簽署任何內容，也不在背景執行任何程序，而 Claude 自身的更新也會同步到每個帳號。[運作原理 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#how-it-works)

## 你能做的事

選單列 App 及其設定視窗僅供 macOS 使用。指令在所有系統都能運作，`update` 和 `bar` 除外。

| 你想要 | 起始方式 | 指南 |
|---|---|---|
| 在獨立視窗中開啟另一個帳號 | `claude-multi-desktop add Work` | [命令](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| 從選單列查看每個帳號的用量並切換帳號 | Claude Multi Desktop Bar | [選單列 App](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| 將工作交給另一個帳號的 Claude Code 工作階段 | 複製其名稱（選單列或 `claude-multi-desktop peers`），然後要求 Claude Code | [跨帳號的工作階段](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address) |
| 選擇某個帳號是否與其他帳號共用 Claude Code 或保持獨立 | 設定視窗 → Accounts → Claude Code，或 `claude-multi-desktop separate Work` / `share Work` | [獨立帳號](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate) |
| 在多個帳號開啟時安裝 Claude 更新 | `claude-multi-desktop update` | [更新 Claude](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#updating-claude-desktop) |
| 在帳號用量即將用完前收到警告，或在設定的用量上限暫停其 Claude Code 工作階段 | 設定視窗 → Accounts → Usage limits | [用量上限](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#usage-limits) |
| 從任何 App 開啟選單列選單 | 設定視窗 → General → Shortcut | [選單列 App](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| 查看已開啟的帳號及其記錄的用量 | `claude-multi-desktop status` | [命令](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| 為每個啟動器設定獨立的圖示和名稱，或稍後變更 | 設定視窗 → Accounts，或 `claude-multi-desktop add Work --icon claude` | [圖示和名稱](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#icons-and-names) |
| 全部操作都不需用到終端機 | 選單列 App（安裝程式、磁碟映像檔或 `bar --install`） | [安裝](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) |
| 在 Claude.app 移動後修復啟動器 | `claude-multi-desktop doctor --fix` | [命令](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| 移除某個帳號，或移除誤登入的帳號 | 設定視窗 → Accounts → Remove Account…，或 `claude-multi-desktop remove Work --delete-data` | [命令](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |

## 新功能

- **0.2.0** · **Windows 和 Linux**：相同指令，每個帳號都在「開始功能表」或「應用程式選單」中。[Windows 和 Linux →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux)
- **0.1.8** · **每個帳號可選擇共用或獨立**：在設定視窗 → Accounts 中的勾選方塊可讓帳號擁有自己的工作階段、記憶、技能、`CLAUDE.md` 和 MCP 伺服器，並從你的複製開始。取消勾選即可恢復共用。[獨立帳號 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **0.1.7** · **檢查 Claude Code 何時需要重新登入**：當 claude.ai 停止提供帳號的 Claude Code 權杖時，選單列 App 會變成紅色，提示你是否需要重新登入或授權 Claude，並在你登入後開啟新的 Code 工作階段。因更新而被 Claude 關閉的帳號也會自動重新開啟。[登入 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#when-claude-code-asks-you-to-sign-in-again)

每個版本都在 [變更記錄](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md) 中。

## 其他工具

多個免費工具都能同時執行多個 Claude Desktop 帳號。它們各自採用不同的做法，適合你的工具取決於你希望共用哪些內容。

| 工具 | 方法 | 選它的時機 | 缺點 |
|---|---|---|---|
| **claude-multi-desktop**（本工具） | 一個適用於 macOS、Windows 和 Linux 的腳本，以及 macOS 上的免費選單列 App；各帳號分開登入；每個帳號可共用一個 `~/.claude` 或使用自己的 | 你想針對每個帳號選擇共用 Claude Code 設定（工作階段可跨帳號傳遞訊息）或獨立設定，而且在 Mac 上能免費獲得即時用量和選單列一鍵更新 | 開啟的視窗會顯示原生 Claude 圖示；在 Mac 上更新 Claude 時會短暫關閉所有帳號（它們會自動重新開啟）；即時用量會讀取每個帳號儲存的登入資訊，因此 macOS 會一次要求存取鑰匙圈 |
| [claude-multiprofile](https://github.com/jmdarre-v/claude-multiprofile) | npm 工具；分開的 Desktop 和 Claude Code 設定檔，提供 `doctor` 指令 | 你希望每個帳號從一開始就完全隔離，包含 Claude Code | 需要 Node.js；新增到一個設定檔的技能必須複製或連結到其他設定檔 |
| [claude-fix](https://github.com/sarhej/claude-fix) | 具有隔離啟動器和可選登入路由器的 Shell 腳本 | 你希望透過 Homebrew 安裝隔離的啟動器 | 開啟的視窗在 Dock 顯示原生 Claude 圖示；如果未啟用路由器，登入連結可能會開啟錯誤的視窗 |
| [Duplex](https://github.com/bnimit/duplex) | 適用於任何 Electron App 的 SwiftUI 應用程式 | 你想要圖形介面，並且也能用於其他 Electron App | 只有第一個副本免費，其他副本需 $9 授權；每個副本在你的 Mac 上重新簽章，並以固定金鑰而非 macOS 鑰匙圈儲存登入資訊 |
| [claude-desktop-twins](https://github.com/dakiquang/claude-desktop-twins) | 透過 Homebrew 的 Bash CLI，為每個帳號建立重新簽章的 Claude.app 副本（各自擁有 bundle id）；另外提供付費選單列 App（Premium） | 你希望每個帳號都作為獨立的 Mac App，擁有自己的 Dock 圖示、Cmd-Tab 入口和通知 | 在免費 CLI 中，副本不會自動更新，因此每次 Claude 更新後需重新建立每個副本；副本不支援 passkey；選單列、各帳號用量和一鍵更新功能在 Premium（$9.99）中，其用量重新整理會透過 Claude Code 並消耗少量用量上限 |
| [claude-desktop-clone](https://github.com/vodongha/claude-desktop-clone) | PowerShell，適用於 Windows；預設共用 Claude Code 設定 | 你只使用 Windows | Cowork 一次只能在一個設定檔中執行 |

## 常見問題

<details>
<summary>兩個帳號同時使用、共用技能和 <code>CLAUDE.md</code>、跨帳號的工作階段、終端機、Dock 圖示、損壞的啟動器、解除安裝，以及是否為官方工具</summary>

### 如何同時使用兩個 Claude 帳號？

執行 `claude-multi-desktop add Work`，開啟 **Claude Work** 並用第二個帳號的電子郵件地址登入。在手機上開啟郵件中的連結，並將顯示的代碼輸入到 Claude Work 視窗中。第一個帳號會繼續在自己的視窗中運作，兩者會並排保持開啟狀態。

### 如何在 Windows 上執行兩個 Claude Desktop 帳號？

在 PowerShell 執行[安裝指令](#快速開始)，開啟新的終端機並執行 `claude-multi-desktop add Work`。Claude Work 就會出現在「開始功能表」中，並以獨立視窗和自己的登入開啟。支援 Windows 10 和 11。選單列 App、即時用量和一鍵更新僅限 macOS 提供。[逐步說明](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-windows.html)

### 如何在 Linux 上執行兩個 Claude Desktop 帳號？

在終端機中執行[安裝指令](#快速開始)，然後輸入 `claude-multi-desktop add Work`。Claude Work 就會出現在應用程式選單中，並以獨立視窗和獨立登入開啟。此工具已在 Ubuntu 22.04 和 24.04 上，搭配 Anthropic 官方套件的 Claude Desktop 測試。選單列 App、即時用量和一鍵更新功能僅限 macOS。[逐步說明](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-linux.html)

### 為什麼第二次開啟 Claude 只會回到同一個視窗？

Claude Desktop 每個資料夾只允許執行一個實例。這個工具的啟動器會以不同的資料夾啟動 Claude，因此會開啟第二個獨立的視窗。

### 我的 Claude Code 技能、`CLAUDE.md` 和 MCP 伺服器是否在每個帳號中都能使用？

是的。每個帳號都會讀取相同的 `~/.claude`，因此這些內容在所有帳號中都能使用，且在某個帳號中所做的變更，下次啟動工作階段時就會出現在其他帳號中。例外情況是你[保持獨立](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)的帳號。

### 我可以讓兩個帳號的 Claude Code 工作階段和記憶保持獨立嗎？

可以。在 Settings → Accounts，勾選 **Keep sessions and setup separate from my other accounts**（將工作階段與設定與我的其他帳號分開），或執行 `claude-multi-desktop separate Work`。該帳號隨後將擁有獨立的工作階段、記憶、技能、`CLAUDE.md`、設定和 MCP 伺服器。取消勾選或執行 `share Work` 即可恢復共用。[詳情](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)

### 不同 Claude 帳號中的 Claude Code 工作階段能否互相溝通？

是的，只要兩個帳號共用 Claude Code 即可。工作階段的名稱就是它的位址：複製一個帳號中的工作階段名稱（從選單列或 `claude-multi-desktop peers` 取得），然後要求另一個帳號的工作階段傳送訊息或接手其工作。這會使用 Claude Code 的 `ListAgents` 和 `SendMessage` 工具，回覆會自動傳回。詳見 [跨帳號溝通的工作階段](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#sessions-talk-across-accounts)。

### 我需要用到終端機嗎？

在 Mac 上，不需要。選單列 App（在 Mac 安裝程式和磁碟映像檔中，請參閱 [安裝](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)）可新增一個帶有名稱和圖示樣式的帳號並開啟其視窗；其設定視窗可重新命名、變更圖示和顏色，或刪除該帳號。命令列可執行相同操作，並且還能讓你用腳本自動化。在 Windows 和 Linux 上，你可以用一個命令新增帳號，然後從選單中開啟。

### 為什麼開啟的視窗會顯示一般的 Claude 圖示？

自訂圖示屬於啟動器。一旦視窗開啟，Dock 或工作列中的圖示和名稱就會由 Claude 提供，而這個工具不會修改 Claude。請從各自的啟動器啟動帳號，這些啟動器都有自己的圖示。

### 啟動器無法開啟。發生了什麼事？

啟動器會記住你建立它時 Claude.app 的位置。如果你移動或重新安裝 Claude.app 到其他位置，`list` 會顯示該啟動器為 `broken`，而 `claude-multi-desktop doctor --fix` 會將它指向新的位置。登入和對話紀錄不會受到影響。

### 這會修改、複製或重新簽署 Claude 嗎？

不。啟動器只會用公開的 Electron 旗標開啟你已安裝的 Claude，不會影響各帳號的原生更新功能。

### 如何移除帳號或卸載？

在選單列 App 中，開啟 Settings → Accounts，選取帳號後選擇 **Remove Account…**；勾選 *Also delete its sign-in and chats on this Mac* 即可移除誤登入的帳號。在終端機中，`claude-multi-desktop remove Work` 會刪除啟動器，而 `remove Work --delete-data` 會一併刪除該帳號的資料夾。若要卸載工具，請先移除你的啟動器，再以安裝時的方式移除指令（例如 `brew uninstall claude-multi-desktop`；Mac 安裝程式的步驟請參閱 [安裝](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)）。你的第一個帳號不會被影響。

### 這是官方的 Anthropic 工具嗎？

不是。這是一個獨立的開源專案，與 Anthropic 無關聯且未獲其認可。「Claude」是 Anthropic 的商標。你登入的每個帳號仍需遵守 Anthropic 的使用條款，詳見 [免責聲明](#免責聲明)。

</details>

## 免責聲明

claude-multi-desktop 是一個獨立的開源專案。它與 Anthropic 無關聯、未獲得其認可或支援。「Claude」和「Claude Desktop」是 Anthropic 的商標。

**預期用途。** 這個工具是為了讓一個人能同時開啟個人和工作用的 Claude 帳號而設計，詳見 [適用對象](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for)。其他用途（例如執行其他類型的設定檔）超出其預期用途，且完全由你自行承擔風險。

**可接受的使用方式。** 只能用於合法用途，且僅能使用你有權使用的 Claude 帳號。請勿用於：

- 濫用用量配額，即繞過、累積、共用或延伸用量上限、速率限制或方案限制，例如在一個帳號達到上限後切換到另一個帳號繼續使用。此專案不支援此類用法；
- 與他人共用帳號或登入，或使用非屬於你的帳號；
- 從事 Anthropic 的《消費者條款》、《商業條款》或《使用政策》，或你的雇主規定所不允許的任何行為。

你須為自己的帳號使用方式負責。Anthropic 可能會限制或關閉違反其條款的帳號，而本專案的作者對此或使用本專案的任何其他後果概不負責。本軟體以「原樣」提供，不提供任何形式的保證（請參閱 [LICENSE](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)）。

## 開發

`bash tests/test.sh` 會在臨時的使用者資料夾中執行測試，並使用替代的 Claude.app。這些測試會建立、列出、修復和移除啟動器，檢查圖示和 plist，結束替代的 Claude 程序，並將假的工作階段對應到帳號，但不會開啟 Claude。`tests/test_linux.sh` 和 `tests/test_windows.ps1` 會在 Linux 和 Windows 上執行相同的測試。CI 會執行這三個測試，並搭配 ShellCheck 使用。`tests/real_linux.sh` 和 `tests/real_windows.ps1` 會在 CI 中使用真正的 Claude Desktop 執行，但不會登入。最上方的示範是從 [`demo/demo.html`](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/demo/demo.html) 提取，並透過 `python3 demo/render.py` 重新建置。

[變更日誌](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md) · [MIT 授權條款](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)
