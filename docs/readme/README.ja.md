# claude-multi-desktop

<!-- languages -->
[English](https://github.com/jackson-cmd/claude-multi-desktop#readme) | [简体中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-CN.md) | [繁體中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-TW.md) | **日本語** | [한국어](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ko.md) | [Español](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.es.md) | [Français](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.fr.md) | [Deutsch](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.de.md) | [Português](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.pt-BR.md)
<!-- /languages -->

このページは翻訳です。[英語の README](https://github.com/jackson-cmd/claude-multi-desktop#readme) が正文です。

**macOS、Windows、Linux で複数の Claude Desktop アカウントを同時に実行します。**各ウィンドウはそれぞれ独自のサインインを保持します。Claude Code ではアカウントごとに選択できます。共有アカウントは 1 つの Claude Code の設定を使用し、セッション同士でメッセージをやり取りできます。個別アカウントは独自のセッション、メモリ、スキル、`CLAUDE.md` を持ちます。Mac では、無料のメニューバーアプリで各アカウントの使用状況をリアルタイムで表示し、すべてのアカウントの Claude をワンクリックで更新できます。

<p>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-macos.ja.svg" alt="macOS 版をダウンロード" height="44"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop-setup.cmd"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-windows.ja.svg" alt="Windows 版をダウンロード" height="44"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.deb"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-linux.ja.svg" alt="Linux 版をダウンロード" height="44"></a>
</p>

- **macOS:** ディスクイメージ (.dmg) を開き、**Claude Multi Desktop Bar** をアプリケーションにドラッグして開きます。設定ウィンドウでアカウントを追加します。
- **Windows:** ファイルをダブルクリックし、新しいアカウントの名前（例: Work）を入力します。**Claude Work** が個別のサインインで開きます。
- **Linux** (Ubuntu および Debian): `.deb` ファイルを開いてインストールし、`claude-multi-desktop add Work` を実行します。

[Claude Desktop](https://claude.ai/download) が必要です。macOS では初回起動時にアプリを開く前に確認が表示されます：[クリックする内容](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#if-macos-blocks-the-app-or-installer)。Windows で *Windows protected your PC* が表示された場合は **More info** をクリックしてから **Run anyway** をクリックします。

各システム用の 1 つのスクリプトで、他にインストールするものはありません。Claude を改変することはありません。

> **非公式で、正当な使用のみを対象としています。** これは、個人用と仕事用の Claude アカウントを持つ1人のユーザー向けに作られています（[対象ユーザー](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for)を参照）。使用制限を回避したり、アカウントを共有したりするために使用しないでください。複数のアカウントを使用して使用制限を悪用することはサポートされていません。[免責事項](#免責事項)を参照してください。

[**マニュアル: 使い方**](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) · [ウェブサイト](https://jackson-cmd.github.io/claude-multi-desktop/ja/) · [完全ガイド](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md) · [テスト済みの内容](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-has-been-tested) · [その他のツール](#その他のツール) · [FAQ](#よくある質問) · [更新履歴](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md)

[![tests](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml/badge.svg)](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)

<p align="center"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/demo.gif" alt="75秒のデモ: claude-multi-desktop add Work を実行するとランチャーが作成され、Work と Personal のアカウントがそれぞれ別のウィンドウで開き、各アカウントでサインインします。両アカウントは 1 つの ~/.claude を共有します。Work アカウントの Claude Code セッション名をメニューバーからコピーして Personal アカウントのセッションに貼り付けると、Personal アカウントが前の作業を引き継ぎます。設定ウィンドウのチェックボックスをオンにすると Work アカウントを個別に設定でき、共有フォルダーが ~/.claude-work（Work 用）と ~/.claude（その他のアカウント用）の 2 つになります。メニューバーアイテムには各アカウントの使用状況が表示され、ワンクリックで Claude を更新できます。設定ウィンドウで Work アカウントに使用制限を設定すると、制限に達するとウィンドウに通知が表示され、Claude Code セッションが一時停止します。セッションはメニューから再開するか、キーボードショートカットで開くことができます。アカウントと数値は例です。" width="860"></p>

## クイックスタート

ダウンロードボタン（上部）が最も簡単な方法です。ターミナルでコマンドをインストールする場合は以下を実行します：

**macOS**

```bash
brew install jackson-cmd/tap/claude-multi-desktop
```

**Windows 10 および 11**、PowerShell で実行；実行後は新しいターミナルを開く：

```powershell
irm https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.ps1 -OutFile "$env:TEMP\claude-multi-desktop.ps1"
powershell -ExecutionPolicy Bypass -File "$env:TEMP\claude-multi-desktop.ps1" install
```

**Linux**; コマンドが見つからない場合は、一度ログアウトして再度ログインしてください:

```bash
mkdir -p ~/.local/bin
curl -fsSL https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop -o ~/.local/bin/claude-multi-desktop
chmod +x ~/.local/bin/claude-multi-desktop
```

各システムで:

```bash
claude-multi-desktop add Work            # a launcher called "Claude Work" with its own sign-in
claude-multi-desktop open Work           # opens a second Claude window; log in with your other account's email
claude-multi-desktop add Main --default  # a launcher for the account you already use
```

Mac では Spotlight や Launchpad、Windows ではスタートメニュー、Linux ではアプリケーションメニューに **Claude Work** と **Claude Main** が他のアプリと並んで表示されます。使用したいアカウントをクリックすると、両方のウィンドウが同時に開いた状態で使用できます。他のアカウントが開いている間、通常の Claude アイコンをクリックしてもそのウィンドウが最前面に表示されるだけなので、最初のアカウントを開くには **Claude Main** を使用してください。各アカウントはそれぞれのウィンドウで 1 回サインインすると、以後はサインイン状態が保持されます。サインインにはメールアドレスを使用し、Google で続行は使わないでください。Claude からメールでリンクが送られてくるので、スマートフォンでそのリンクを開き、表示されるコードをアカウントのウィンドウに入力します。このコンピューターでリンクや Google サインインをクリックすると、別のアカウントのウィンドウに表示される場合があります。

初めてお使いの方へ：Macの場合は、[マニュアル](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md)に、インストールから2番目のアカウントの追加、日常的な使い方まで、画像付きで手順が載っています。他のシステムとの違いは[Windows および Linux](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux)を参照してください。

クリック操作を好む方へ：Macの場合、`claude-multi-desktop bar --install`を実行すると[メニューバーアプリ](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar)が追加され、その設定ウィンドウでアカウントの追加、名前変更、スタイル変更、削除が行えます。Homebrewを使わない場合は、[ディスクイメージ (.dmg)](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg)をダウンロードしてアプリをアプリケーションフォルダにドラッグするか、[インストール](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)ページで他の方法（Mac用インストーラー（コマンドも追加）、PyPI、Claude Codeプラグイン）をご確認ください。

## なぜ異なるのか

他のほとんどのツールはこの選択を自動で行います。claude-multi-desktop ではサインインは常に個別で、各アカウントごとにチェックボックスで Claude Code の設定を共有するか個別とするかを選択できます。

- **共有: すべてのアカウントで 1 つの Claude Code の設定を使用します。** これがデフォルトです。あるアカウントで設定したスキル、`CLAUDE.md`、メモリ、MCP サーバーは、すべてのアカウントで利用できます。これは、すべてのアカウントが同じ `~/.claude` を読み込むためです。[共有される内容 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-is-shared-and-what-is-not)
- **個別: アカウントごとに独自の Claude Code を使用します。** チェックボックスにチェックを入れると、そのアカウントは独自のセッション、メモリ、スキル、`CLAUDE.md`、設定、MCP サーバーを持つようになり、以降の作業はそのアカウント内に保持されます。以前のセッションも引き継がれ、いつでも共有に戻すことができます。[方法 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **共有アカウント間でセッションが連携します。** セッションの名前はそのアドレスです。あるアカウントの Claude Code セッション名をコピーして別のアカウントのセッションに渡すと、そのセッションは Claude Code 組み込みの `ListAgents` や `SendMessage` ツールを使ってメッセージを送信できます。例えば、作業を引き継ぐことができます。[方法 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address)
- **macOS 用の無料メニューバーアプリ。** 各アカウントの 5 時間ごとおよび週次使用状況をリアルタイムで表示し、リセット時間も確認できます。アカウントの切り替え、ダウンロードした Claude の更新をすべてのアカウントに一括でインストールするワンクリック操作、アカウントの名前変更、スタイル変更、並べ替え、削除ができる設定ウィンドウを備えています。ライセンスキー、トライアル、アカウントは不要です。[メニューバー →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar)
- **Claude は元のまま動作します。** 各ランチャーは、Electron の公開フラグ `--user-data-dir` を使用して、既存の Claude を起動します。Claude のコピーは作成せず、再署名もバックグラウンドでの実行も行いません。Claude 自体の更新はすべてのアカウントに反映されます。[動作の仕組み →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#how-it-works)

## できること

メニューバーアプリとその設定ウィンドウは macOS 用です。コマンドはすべてのシステムで動作します (`update` と `bar` を除く)。

| 目的 | 開始方法 | ガイド |
|---|---|---|
| 別のアカウントを個別のウィンドウで開く | `claude-multi-desktop add Work` | [コマンド](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| メニューバーから各アカウントの使用状況を確認し、アカウントを切り替える | Claude Multi Desktop Bar | [メニューバーアプリ](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| 別のアカウントの Claude Code セッションに作業を引き渡す | 名前をコピー（メニューバーまたは `claude-multi-desktop peers`）、Claude Code に依頼 | [アカウント間のセッション](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address) |
| アカウントが他のアカウントと Claude Code の設定を共有するか、個別に保持するかを選択 | 設定 (Settings) → アカウント (Accounts) → Claude Code、または `claude-multi-desktop separate Work` / `share Work` | [アカウントを個別に保持](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate) |
| 複数のアカウントが開いている状態で Claude を更新 | `claude-multi-desktop update` | [Claude Desktop の更新](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#updating-claude-desktop) |
| アカウントの使用制限に達する前に警告を受ける、または設定した制限で Claude Code セッションを一時停止 | 設定 (Settings) → アカウント (Accounts) → 使用制限 (Usage limits) | [使用制限](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#usage-limits) |
| 任意のアプリからメニューバーメニューを開く | 設定 (Settings) → 全般 (General) → ショートカット (Shortcut) | [メニューバーアプリ](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| 開いているアカウントとその記録された使用状況を確認 | `claude-multi-desktop status` | [コマンド](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| 各ランチャーに独自のアイコンと名前を付ける、または後で変更 | 設定 (Settings) → アカウント (Accounts)、または `claude-multi-desktop add Work --icon claude` | [アイコンと名前](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#icons-and-names) |
| ターミナルを使わずにすべてを行う | メニューバーアプリ（インストーラー (.pkg)、ディスクイメージ (.dmg) または `bar --install`） | [インストール](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) |
| Claude.app が移動した後にランチャーを修復 | `claude-multi-desktop doctor --fix` | [コマンド](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| アカウントを削除、または誤ってサインインしたアカウントを削除 | 設定 (Settings) → アカウント (Accounts) → アカウントを削除 (Remove Account…)、または `claude-multi-desktop remove Work --delete-data` | [コマンド](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |

## 新着情報

- **0.2.0** · **Windows および Linux**: 同じコマンドで、各アカウントがスタートメニューまたはアプリケーションメニューに表示されます。[Windows および Linux →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux)
- **0.1.8** · **各アカウントで共有または個別に選択可能**: 設定 (Settings) → アカウント (Accounts) にあるチェックボックスで、アカウントに独自のセッション、メモリ、スキル、`CLAUDE.md`、MCP サーバーを割り当てられます（現在の設定をコピーして開始）。チェックを外すと再び共有されます。[アカウントを個別にする →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **0.1.7** · **Claude Code が新しいサインインを要求しているときを確認**: claude.ai がアカウントの Claude Code にトークンを提供しなくなると、メニューバーアプリが赤くなり、再度サインインするか Claude を承認するかを表示します。サインインが完了すると新しい Code セッションが開きます。アップデートで Claude がアカウントを閉じた場合は、再び開きます。[サインイン →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#when-claude-code-asks-you-to-sign-in-again)

各リリースの内容は [変更履歴](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md) に掲載されています。

## その他のツール

複数の無料ツールで、複数の Claude Desktop アカウントを同時に実行できます。それぞれのツールで選択肢が異なり、どれを使うかは、何を共有したいかによります。

| Tool | Approach | Pick it when | Downside |
|---|---|---|---|
| **claude-multi-desktop** (this) | macOS、Windows、Linux 用の 1 つのスクリプトと、macOS 用の無料メニューバーアプリ；アカウントごとに個別のサインイン；各アカウントは 1 つの `~/.claude` を共有するか、個別のものを使用 | アカウントごとに、Claude Code の設定を共有（アカウント間でセッションがメッセージをやり取り）するか個別にするかを選択したい場合、また Mac ではリアルタイムの使用状況とメニューバーからのワンクリック更新を無料で利用したい場合 | 開いているウィンドウには通常の Claude アイコンが表示される；Mac では Claude を更新するとすべてのアカウントが一時的に閉じる（自動で再開）；リアルタイムの使用状況は各アカウントの保存されたサインインを読み取るため、macOS がキーチェーンアクセスを 1 回確認する |
| [claude-multiprofile](https://github.com/jmdarre-v/claude-multiprofile) | npm ツール；Desktop と Claude Code のプロファイルを個別に管理、`doctor` コマンドあり | 最初からすべてのアカウントを完全に分離させたい場合（Claude Code も含む） | Node.js が必要；1 つのプロファイルに追加したスキルは、他のプロファイルにコピーまたはリンクする必要あり |
| [claude-fix](https://github.com/sarhej/claude-fix) | 孤立したランチャーとオプションのサインインルーターを備えたシェルスクリプト | Homebrew を通じて孤立したランチャーをインストールしたい場合 | 開いているウィンドウには Dock に通常の Claude アイコンが表示される；ルーターがオンでないと、サインインリンクが間違ったウィンドウに届く場合あり |
| [Duplex](https://github.com/bnimit/duplex) | 任意の Electron アプリ用の SwiftUI アプリ | GUI を使いたい場合、または他の Electron アプリも使用したい場合 | 初回コピーのみ無料、追加は $9 のライセンスが必要；各コピーは Mac 上で再署名され、macOS キーチェーンではなく固定キーでサインインを保持 |
| [claude-desktop-twins](https://github.com/dakiquang/claude-desktop-twins) | Homebrew 経由の Bash CLI；アカウントごとに独自の bundle id を持つ再署名された Claude.app のコピーを作成；その上に有料のメニューバーアプリ（Premium） | 各アカウントを独自の Mac アプリとして、独自の Dock アイコン、Cmd-Tab エントリ、通知を持たせたい場合 | 無料 CLI ではコピーは自動更新されないため、Claude 更新後は各コピーを再ビルドする必要あり；コピーではパスキーが動作しない；メニューバー、アカウントごとの使用状況、ワンボタン更新は Premium ($9.99) で利用可能、その使用状況の更新は Claude Code 経由で行われ、使用制限をわずかに消費 |
| [claude-desktop-clone](https://github.com/vodongha/claude-desktop-clone) | Windows 用の PowerShell；プロファイルはデフォルトで Claude Code を共有 | Windows のみを使用する場合 | Cowork は 1 つのプロファイルでのみ実行可能 |

## よくある質問

<details>
<summary>2つのアカウントを同時に使用、共有するスキルと<code>CLAUDE.md</code>、アカウント間のセッション、Terminal、Dockアイコン、壊れたランチャー、アンインストール、公式かどうか</summary>

### 2 つの Claude アカウントを同時に使うには？

`claude-multi-desktop add Work` を実行し、**Claude Work** を開いて 2 番目のアカウントのメールアドレスでサインインします。スマートフォンで送信されたメールのリンクを開き、表示されたコードを Claude Work ウィンドウに入力します。1 番目のアカウントはそのまま自分のウィンドウで動作し、両方のウィンドウが並んで開いたままになります。

### Windows で 2 つの Claude Desktop アカウントを実行するには？

PowerShell で[インストールコマンド](#クイックスタート)を実行し、新しいターミナルを開いて `claude-multi-desktop add Work` を実行します。すると、スタートメニュー（Start menu）に Claude Work が追加され、独自のウィンドウで独自のサインインで開きます。Windows 10 および 11 で動作します。メニューバーアプリ、リアルタイムの使用状況、ワンクリック更新は macOS 専用です。[詳細ガイド](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-windows.html)

### Linux で 2 つの Claude Desktop アカウントを実行するには？

ターミナルで[インストールコマンド](#クイックスタート)を実行し、`claude-multi-desktop add Work` を入力します。すると、Claude Work がアプリケーションメニューに表示され、独自のウィンドウで独自のサインイン状態で開きます。Anthropic のパッケージから入手した Claude Desktop を搭載した Ubuntu 22.04 および 24.04 で動作を確認しています。メニューバーアプリ、リアルタイムの使用状況表示、ワンクリック更新は macOS 専用です。[詳細手順](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-linux.html)

### 2 つ目の Claude を開くと、同じウィンドウが表示されるのはなぜですか？

Claude Desktop では、1つのデータフォルダーにつき1つの実行中のコピーのみが許可されています。このツールのランチャーは、異なるデータフォルダーで Claude を起動するため、2つ目の独立したウィンドウが開きます。

### 各アカウントで Claude Code のスキル、`CLAUDE.md`、MCP サーバーは動作しますか？

はい。すべてのアカウントで同じ `~/.claude` を読み込むため、どこでも利用でき、あるアカウントで行った変更は、次にセッションを開始した際に他のアカウントにも反映されます。例外は、[個別に保持](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate) するアカウントです。

### 2 つのアカウントの Claude Code のセッションとメモリを個別に保つことはできますか？

はい。設定 → Accounts で **Keep sessions and setup separate from my other accounts** にチェックを入れるか、`claude-multi-desktop separate Work` を実行します。これにより、そのアカウントは独自のセッション、メモリ、スキル、`CLAUDE.md`、設定、MCP サーバーを持つようになります。チェックを外すか、`share Work` を実行すると、再び共有されます。[詳細](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)

### 異なる Claude アカウント間で Claude Code セッションは相互に通信できますか？

はい。2つのアカウントでClaude Codeを共有している場合、セッション名がそのアドレスになります。1つのアカウントのセッション名（メニューバーまたは`claude-multi-desktop peers`から）をコピーし、別のアカウントのセッションにそのセッションへのメッセージ送信や作業の引き継ぎを依頼します。これはClaude Codeの`ListAgents`と`SendMessage`ツールを使用し、返信は自動的に戻ってきます。詳細は[アカウント間でセッションを連携させる](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#sessions-talk-across-accounts)を参照してください。

### Terminal は必要ですか？

Macの場合は不要です。メニューバーアプリ（Mac用インストーラーとディスクイメージに含まれています。[インストール](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)を参照）で、アカウントに名前とアイコンスタイルを設定してウィンドウを開くことができます。設定ウィンドウで名前を変更したり、アイコンや色を変更したり、アカウントを削除したりできます。コマンドラインでも同じ操作が可能で、スクリプト化もできます。WindowsとLinuxの場合は、1つのコマンドでアカウントを追加し、メニューから開きます。

### 開いているウィンドウに通常の Claude アイコンが表示されるのはなぜですか？

カスタムアイコンはランチャーに属しています。ウィンドウが開くと、Dock やタスクバーに表示されるアイコンと名前は Claude 自身のものになり、このツールは Claude を変更しません。ランチャー（それぞれ独自のアイコンを持つ）からアカウントを起動してください。

### ランチャーが開かなくなりました。原因は何ですか？

ランチャーは作成した際の Claude.app の場所を記憶しています。Claude.app を移動したり、別の場所に再インストールしたりすると、`list` コマンドでそのランチャーは `broken` と表示され、`claude-multi-desktop doctor --fix` を実行すると新しい場所を指定します。サインインやチャットは変更されません。

### Claude を変更、コピー、再署名しますか？

いいえ。ランチャーは既にインストールされている Claude を公開の Electron フラグを使って開くだけです。各アカウントの Claude 自体の更新は引き続き機能します。

### アカウントを削除するか、アンインストールするには？

メニューバーアプリで Settings → Accounts を開き、アカウントを選択して **Remove Account…** を選びます。間違えてサインインしたアカウントを削除する場合は、*Also delete its sign-in and chats on this Mac* にチェックを入れてください。ターミナルで `claude-multi-desktop remove Work` を実行するとランチャーが削除され、`remove Work --delete-data` を実行するとそのアカウントのフォルダも削除されます。ツールをアンインストールするには、ランチャーを削除してから、インストールした方法でコマンドを削除してください（例：`brew uninstall claude-multi-desktop`。Mac用インストーラーの手順は [Install](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) にあります）。最初のアカウントが影響を受けることはありません。

### これは Anthropic 公式のツールですか？

いいえ。これは独立したオープンソースプロジェクトであり、Anthropic と提携しているわけでも、Anthropic によって承認されているわけでもありません。「Claude」は Anthropic の商標です。サインインする各アカウントは引き続き Anthropic の利用規約の対象となります。[免責事項](#免責事項)を参照してください。

</details>

## 免責事項

claude-multi-desktop は独立したオープンソースプロジェクトです。Anthropic と提携、承認、サポートを受けているわけではありません。「Claude」および「Claude Desktop」は Anthropic の商標です。

**想定される使用方法。** このツールは、[対象ユーザー](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for)に記載されているように、個人用と仕事用の Claude アカウントを並べて同時に使用する1人のユーザー向けに作られています。その他の使用方法（例えば、他の種類のプロファイルを実行するなど）は、想定された使用方法の範囲外であり、完全に自己責任となります。

**許容される使用方法。** このツールは、正当な目的で、かつ自分が使用権を持つ Claude アカウントでのみ使用してください。以下のような使用は禁止します：

- 使用制限、レート制限、プランの制限を回避、集約、共有、または延長するため（例えば、1つのアカウントが制限に達した後に別のアカウントに切り替えて作業を続けるなど）。このプロジェクトはそのような使用方法をサポートしません。
- 他の人とアカウントやサインインを共有したり、自分のものではないアカウントを使用したりすること。
- Anthropic の消費者利用規約、商用利用規約、使用ポリシー、または雇用主のルールで許可されていないこと。

アカウントの使用方法はご自身の責任です。Anthropic は、利用規約に違反するアカウントを制限または閉鎖する場合があります。このプロジェクトの作成者は、そのような結果や、このツールの使用に伴うその他のいかなる結果についても、一切の責任を負いません。ソフトウェアは「現状のまま」で提供され、いかなる保証もありません（[LICENSE](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE) を参照）。

## 開発

`bash tests/test.sh` は、一時的なホームフォルダー内で代替の Claude.app を使用してテストを実行します。ランチャーの作成、一覧表示、修復、削除、アイコンと plist の確認、代替 Claude プロセスの終了、フェイクセッションとアカウントのマッピングを行いますが、Claude 自体は開きません。`tests/test_linux.sh` と `tests/test_windows.ps1` は、Linux と Windows で同様のテストを実行します。CI では、これら 3 つのテストに加えて ShellCheck も実行されます。`tests/real_linux.sh` と `tests/real_windows.ps1` は、CI で実際の Claude Desktop を使用して実行されますが、サインインは行いません。上部のデモは [`demo/demo.html`](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/demo/demo.html) から取得され、`python3 demo/render.py` で再構築されます。

[変更履歴](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md) · [MIT ライセンス](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)
