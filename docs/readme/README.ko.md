# claude-multi-desktop

<!-- languages -->
[English](https://github.com/jackson-cmd/claude-multi-desktop#readme) | [简体中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-CN.md) | [繁體中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-TW.md) | [日本語](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ja.md) | **한국어** | [Español](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.es.md) | [Français](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.fr.md) | [Deutsch](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.de.md) | [Português](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.pt-BR.md)
<!-- /languages -->

이 페이지는 번역본입니다. [영어 README](https://github.com/jackson-cmd/claude-multi-desktop#readme)가 기준이 됩니다.

**macOS, Windows, Linux에서 여러 Claude Desktop 계정을 동시에 실행합니다.** 각 창은 자체 로그인을 유지합니다. Claude Code는 계정별로 선택할 수 있습니다. 공유 계정은 하나의 설정을 사용하며, 세션끼리 메시지를 주고받을 수 있습니다. 개별 계정은 자체 세션, 메모리, 기술 및 `CLAUDE.md`를 가집니다. Mac에서는 무료 메뉴 바 앱을 통해 모든 계정의 사용량을 실시간으로 확인하고, 한 번의 클릭으로 모든 계정의 Claude를 업데이트할 수 있습니다.

<p>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-macos.ko.svg" alt="macOS용 다운로드" height="44"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop-setup.cmd"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-windows.ko.svg" alt="Windows용 다운로드" height="44"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.deb"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-linux.ko.svg" alt="Linux용 다운로드" height="44"></a>
</p>

- **macOS:** 디스크 이미지(.dmg)를 열고 **Claude Multi Desktop Bar**을 응용 프로그램(Applications)에 드래그한 후 열면 환경설정 창(Settings window)에서 계정을 추가할 수 있습니다.
- **Windows:** 파일을 더블클릭하고 새 계정 이름(예: Work)을 입력하면 **Claude Work**이 자체 로그인 창과 함께 열립니다.
- **Linux** (Ubuntu 및 Debian): `.deb` 파일을 열어 설치한 후 `claude-multi-desktop add Work`을 실행합니다.

[Claude Desktop](https://claude.ai/download)이 필요합니다. macOS는 앱을 열기 전에 한 번 확인합니다: [클릭할 내용](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#if-macos-blocks-the-app-or-installer). Windows에서 *Windows protected your PC*가 표시되면 **More info**(자세한 정보)를 클릭한 후 **Run anyway**(그래도 실행)를 클릭합니다.

각 시스템용 스크립트 하나로, 추가 설치가 필요 없습니다. Claude는 수정하지 않습니다.

> **비공식이며, 정당한 용도로만 사용하세요.** 개인용과 업무용 Claude 계정을 각각 사용하는 한 사람용으로 제작되었습니다(대상자 확인: [누구를 위한 도구인가요](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for)). 사용 한도를 우회하거나 계정을 공유하는 용도로 사용하지 마세요. 여러 계정을 사용하여 사용량 할당량을 남용하는 것은 지원되지 않습니다. [면책 조항](#면책-조항)을 참조하세요.

[**사용 방법(매뉴얼)**](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) · [웹사이트](https://jackson-cmd.github.io/claude-multi-desktop/ko/) · [상세 가이드](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md) · [테스트된 내용](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-has-been-tested) · [다른 도구](#기타-도구) · [자주 묻는 질문](#자주-묻는-질문) · [변경 내역](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md)

[![tests](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml/badge.svg)](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)

<p align="center"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/demo.gif" alt="75초 데모: claude-multi-desktop add Work 명령으로 런처가 생성됩니다. Work와 Personal 계정은 각각의 창에서 개별 로그인으로 열리며, 하나의 ~/.claude 폴더를 공유합니다. Work 계정의 Claude Code 세션 이름이 메뉴 바에서 복사되어 Personal 계정의 세션에 붙여넣으면, Personal 계정에서 작업이 중단된 지점을 물어보고 작업을 인계받습니다. 이후 환경설정 창의 체크박스를 통해 Work 계정을 개별로 설정하면, 공유하던 하나의 폴더가 ~/.claude-work(Work 계정용)과 ~/.claude(기타 계정용) 두 개로 나뉩니다. 메뉴 바 앱에서는 각 계정의 사용량을 표시하고, 한 번의 클릭으로 Claude를 업데이트할 수 있습니다. Work 계정의 사용 한도를 환경설정 창에서 설정하면, 한도에 도달 시 창에 알림이 표시되고 Claude Code 세션이 일시 중지됩니다. 이후 메뉴 바나 단축키를 통해 세션을 다시 시작할 수 있습니다. 계정과 숫자는 예시입니다." width="860"></p>

## 빠른 시작

상단에 있는 다운로드 버튼이 가장 빠른 방법입니다. 터미널에서 명령을 설치하려면:

**macOS**

```bash
brew install jackson-cmd/tap/claude-multi-desktop
```

**Windows 10 및 11**, PowerShell에서 실행; 이후 새로운 터미널을 열기:

```powershell
irm https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.ps1 -OutFile "$env:TEMP\claude-multi-desktop.ps1"
powershell -ExecutionPolicy Bypass -File "$env:TEMP\claude-multi-desktop.ps1" install
```

**Linux**; 로그아웃 후 다시 로그인하면 명령어가 없으면:

```bash
mkdir -p ~/.local/bin
curl -fsSL https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop -o ~/.local/bin/claude-multi-desktop
chmod +x ~/.local/bin/claude-multi-desktop
```

그다음 모든 시스템에서:

```bash
claude-multi-desktop add Work            # a launcher called "Claude Work" with its own sign-in
claude-multi-desktop open Work           # opens a second Claude window; log in with your other account's email
claude-multi-desktop add Main --default  # a launcher for the account you already use
```

이제 모든 시스템에서 **Claude Work**와 **Claude Main**이 다른 앱과 함께 표시됩니다: Mac에서는 Spotlight와 Launchpad에, Windows에서는 시작 메뉴에, Linux에서는 응용 프로그램 메뉴에 있습니다. 사용하려는 계정을 클릭하면 두 계정 모두 옆에서 열려 있습니다. 다른 계정이 열려 있는 동안 일반 Claude 아이콘은 해당 창만 앞으로 가져오므로, 첫 번째 계정을 열려면 **Claude Main**을 사용하세요. 각 계정은 자체 창에서 한 번 로그인하면 그 이후에는 로그인 상태가 유지됩니다. Google로 계속하기가 아닌 이메일 주소로 로그인하세요. Claude에서 링크를 이메일로 보내면, 휴대폰에서 링크를 열고 해당 페이지에 표시된 코드를 계정 창에 입력하세요. 이 컴퓨터에서 링크나 Google 로그인을 클릭하면 다른 계정 창으로 연결될 수 있습니다.

새로 사용하시나요? Mac에서는 [매뉴얼](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md)에서 설치부터 두 번째 계정 추가, 일상 사용까지 단계별로 그림과 함께 안내합니다. 다른 시스템의 차이점은 [Windows 및 Linux](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux)에서 확인하세요.

클릭으로 설치하고 싶으신가요? Mac에서 `claude-multi-desktop bar --install`을 실행하면 [메뉴 바 앱](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar)이 추가되며, 해당 앱의 환경설정 창에서 계정을 추가, 이름 변경, 스타일 변경 및 삭제할 수 있습니다. Homebrew를 사용하지 않나요? [디스크 이미지(.dmg)](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg)를 다운로드하여 앱을 Applications로 드래그하거나, [설치 방법](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)을 참조하여 Mac 설치 프로그램(.pkg)(이렇게 하면 명령어도 추가됨), PyPI, Claude Code 플러그인 등 다른 방법을 확인하세요.

## 왜 다른가요

대부분의 다른 도구는 이 선택을 대신 해줍니다. 여기서는 로그인이 항상 개별이며, 각 계정별로 체크박스를 통해 Claude Code 설정을 공유할지 개별로 사용할지 결정합니다.

- **공유: 모든 계정에서 하나의 Claude Code 설정 사용.** 기본 설정입니다. 한 계정에서 설정된 스킬, `CLAUDE.md`, 메모리, MCP 서버가 모든 계정에서 동작합니다. 모든 계정에서 동일한 `~/.claude`를 읽기 때문입니다. [공유되는 내용 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-is-shared-and-what-is-not)
- **개별: 각 계정의 자체 Claude Code.** 체크박스를 선택하면 해당 계정은 자체 세션, 메모리, 스킬, `CLAUDE.md`, 설정 및 MCP 서버를 사용하며, 이후 작업은 해당 계정에서만 유지됩니다. 이전 세션도 함께 이동하며, 언제든 다시 공유로 전환할 수 있습니다. [방법 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **공유 계정 간 세션 연결.** 세션의 이름은 주소입니다. 한 계정의 Claude Code 세션 이름을 복사하여 다른 계정의 세션에 제공하면, 해당 세션이 Claude Code의 기본 제공 `ListAgents` 및 `SendMessage` 도구를 사용하여 메시지를 주고받을 수 있습니다(예: 작업을 인계받기). [방법 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address)
- **macOS용 무료 메뉴 바 앱.** 모든 계정의 5시간 및 주간 사용량과 초기화 시간을 실시간으로 확인할 수 있으며, 계정 전환, 다운로드된 Claude 업데이트를 모든 계정에 한 번의 클릭으로 설치, 계정 이름 변경, 스타일 수정, 순서 변경 또는 삭제를 위한 환경설정 창을 제공합니다. 라이선스 키, 체험판 또는 계정 연결이 필요 없습니다. [메뉴 바 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar)
- **Claude는 원래 상태 그대로 유지.** 각 런처는 Electron의 공개 `--user-data-dir` 플래그를 사용하여 기존 Claude를 열며, Claude를 복사하지 않고, 재서명하지 않으며, 백그라운드에서 아무것도 실행하지 않습니다. Claude의 자체 업데이트는 모든 계정에 적용됩니다. [동작 방식 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#how-it-works)

## 할 수 있는 일

메뉴 바 앱과 환경설정 창은 macOS용입니다. 명령어는 모든 시스템에서 동작하며, `update`와 `bar`는 제외됩니다.

| 원하는 작업 | 시작 방법 | 가이드 |
|---|---|---|
| 개별 창에서 다른 계정 열기 | `claude-multi-desktop add Work` | [명령어](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| 메뉴 바에서 모든 계정의 사용량 확인 및 계정 전환 | Claude Multi Desktop Bar | [메뉴 바](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| 다른 계정의 Claude Code 세션에 작업 전달 | 이름 복사(메뉴 바 또는 `claude-multi-desktop peers`),然后 Claude Code에 요청 | [계정 간 세션](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address) |
| 계정이 Claude Code 설정을 다른 계정과 공유할지 개별로 사용할지 선택 | Settings → Accounts → Claude Code, 또는 `claude-multi-desktop separate Work` / `share Work` | [개별 계정](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate) |
| 여러 계정이 열려 있는 동안 Claude 업데이트 설치 | `claude-multi-desktop update` | [Claude Desktop 업데이트](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#updating-claude-desktop) |
| 계정 사용 한도 경고 받기 또는 설정된 한도에서 Claude Code 세션 일시 중지 | Settings → Accounts → Usage limits | [사용 한도](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#usage-limits) |
| 모든 앱에서 메뉴 바 메뉴 열기 | Settings → General → Shortcut | [메뉴 바](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| 열려 있는 계정과 기록된 사용량 확인 | `claude-multi-desktop status` | [명령어](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| 각 런처에 고유 아이콘과 이름 지정 또는 나중에 변경 | Settings → Accounts, 또는 `claude-multi-desktop add Work --icon claude` | [아이콘 및 이름](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#icons-and-names) |
| 터미널 없이 모두 수행 | 메뉴 바 앱(설치 프로그램(.pkg), 디스크 이미지(.dmg) 또는 `bar --install`) | [설치](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) |
| Claude.app이 이동한 후 런처 복구 | `claude-multi-desktop doctor --fix` | [명령어](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| 계정 삭제 또는 실수로 로그인한 계정 제거 | Settings → Accounts → Remove Account…, 또는 `claude-multi-desktop remove Work --delete-data` | [명령어](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |

## 새로운 기능

- **0.2.0** · **Windows 및 Linux**: 동일한 명령어로, 각 계정이 시작 메뉴(Start menu) 또는 응용 프로그램 메뉴에 표시됩니다. [Windows 및 Linux →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux)
- **0.1.8** · **각 계정별로 공유 또는 개별 선택 가능**: 환경설정(Settings) → 계정(Accounts)에서 체크박스를 통해 계정의 세션, 기억, 기술, `CLAUDE.md` 및 MCP 서버를 자신의 복사본으로 개별적으로 사용할 수 있습니다. 체크를 해제하면 다시 공유됩니다. [개별 계정 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **0.1.7** · **Claude Code에서 새로운 로그인이 필요한 경우 확인**: claude.ai에서 계정의 Claude Code 토큰 제공이 중단되면 메뉴 바가 빨간색으로 변하며, 다시 로그인하거나 Claude를 승인해야 하는지 표시하고, 로그인 후 새로운 Code 세션을 엽니다. 업데이트로 인해 Claude에서 닫힌 계정은 다시 열립니다. [로그인 →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#when-claude-code-asks-you-to-sign-in-again)

모든 릴리스는 [변경 로그](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md)에 있습니다.

## 기타 도구

여러 무료 도구로 Claude Desktop 계정을 여러 개 동시에 실행할 수 있습니다. 각 도구는 서로 다른 방식을 사용하며, 어떤 도구가 적합한지는 공유하고 싶은 내용에 따라 달라집니다.

| Tool | Approach | Pick it when | Downside |
|---|---|---|---|
| **claude-multi-desktop** (this) | macOS, Windows, Linux용 하나의 스크립트와 macOS용 무료 메뉴 바 앱; 개별 로그인; 각 계정은 하나의 `~/.claude`를 공유하거나 자체 폴더 사용 | 계정별로 Claude Code 설정을 공유(계정 간 세션 메시지 교환 가능) 또는 개별로 사용하고, Mac에서는 실시간 사용량과 메뉴 바에서 한 번의 클릭으로 업데이트를 무료로 이용하고 싶을 때 | 열린 창에는 일반 Claude 아이콘이 표시됨; Mac에서 Claude 업데이트 시 모든 계정 창이 잠시 닫혔다가 자동으로 다시 열림; 실시간 사용량은 각 계정의 저장된 로그인을 읽으므로 macOS에서 키체인 접근 권한을 한 번 요청함 |
| [claude-multiprofile](https://github.com/jmdarre-v/claude-multiprofile) | npm 도구; Desktop과 Claude Code 프로필 분리, `doctor` 명령어 제공 | 모든 계정을 처음부터 격리(Claude Code 포함)하고 싶을 때 | Node.js 필요; 한 프로필에 추가된 스킬은 다른 프로필로 복사 또는 링크해야 함 |
| [claude-fix](https://github.com/sarhej/claude-fix) | 격리된 런처와 선택적 로그인 라우터가 있는 셸 스크립트 | Homebrew를 통해 격리된 런처를 설치하고 싶을 때 | 열린 창에는 Dock에 일반 Claude 아이콘이 표시됨; 라우터가 켜져 있지 않으면 로그인 링크가 잘못된 창으로 연결될 수 있음 |
| [Duplex](https://github.com/bnimit/duplex) | 모든 Electron 앱용 SwiftUI 앱 | GUI를 원하고 다른 Electron 앱도 사용하고 싶을 때 | 첫 번째 복사본만 무료, 추가는 $9 라이선스 필요; 각 복사본은 Mac에서 재서명되며 고정 키로 로그인을 유지( macOS 키체인 대신) |
| [claude-desktop-twins](https://github.com/dakiquang/claude-desktop-twins) | Homebrew를 통한 Bash CLI로 각 계정별로 고유 bundle id를 가진 Claude.app 복사본을 빌드; 유료 메뉴 바 앱(Premium) 제공 | 각 계정을 고유한 Mac 앱(Dock 아이콘, Cmd-Tab 항목, 알림)으로 사용하고 싶을 때 | 무료 CLI로 빌드한 복사본은 자동 업데이트되지 않으므로 Claude 업데이트 후 각 복사본을 재빌드해야 함; 복사본에서 passkey가 동작하지 않음; 메뉴 바, 계정별 사용량, 일회성 업데이트는 Premium($9.99)에 포함되며, Premium의 사용량 갱신은 Claude Code를 통해 이루어져 사용 한도를 소량 소비함 |
| [claude-desktop-clone](https://github.com/vodongha/claude-desktop-clone) | Windows용 PowerShell; 기본적으로 Claude Code를 공유하는 프로필 | Windows만 사용할 때 | Cowork는 한 번에 하나의 프로필에서만 실행됨 |

## 자주 묻는 질문

<details>
<summary>두 계정을 동시에 사용, 공유 스킬 및 <code>CLAUDE.md</code>, 계정 간 세션, 터미널, Dock 아이콘, 손상된 런처, 제거, 공식 여부</summary>

### 두 Claude 계정을 동시에 사용하려면 어떻게 하나요?

`claude-multi-desktop add Work`를 실행한 후 **Claude Work**을 열고 두 번째 계정의 이메일 주소로 로그인합니다. 휴대폰에서 이메일로 받은 링크를 열고 표시된 코드를 Claude Work 창에 입력합니다. 첫 번째 계정은 자신의 창에서 계속 작동하며, 두 계정 모두 동시에 열려 있습니다.

### Windows에서 두 개의 Claude Desktop 계정을 어떻게 실행하나요?

PowerShell에서 [설치 명령어](#빠른-시작)를 실행한 후 새 터미널을 열고 `claude-multi-desktop add Work`를 실행합니다. 그러면 Claude Work이 시작 메뉴(Start menu)에 추가되며, 자체 창에서 자체 로그인으로 열립니다. Windows 10과 11에서 동작합니다. 메뉴 바 앱, 실시간 사용량 표시, 원클릭 업데이트는 macOS에서만 제공됩니다. [단계별 가이드](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-windows.html)

### Linux에서 두 개의 Claude Desktop 계정을 어떻게 실행하나요?

터미널에서 [빠른 시작](#빠른-시작)의 설치 명령어를 실행한 후 `claude-multi-desktop add Work`을 입력합니다. 그러면 Claude Work이 응용 프로그램 메뉴에 추가되며, 자체 창과 로그인으로 열립니다. Ubuntu 22.04 및 24.04에서 Anthropic 패키지의 Claude Desktop으로 테스트되었습니다. 메뉴 바 앱, 실시간 사용량, 원클릭 업데이트는 macOS에서만 지원됩니다. [단계별 가이드](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-linux.html)

### 두 번째로 Claude를 열면 왜 같은 창이 다시 열리나요?

Claude Desktop은 데이터 폴더당 하나의 실행 인스턴스만 허용합니다. 이 도구의 런처는 다른 데이터 폴더로 Claude를 시작하므로 두 번째 독립적인 창이 열립니다.

### 모든 계정에서 Claude Code 기술, `CLAUDE.md` 및 MCP 서버가 작동하나요?

예. 모든 계정에서 동일한 `~/.claude`를 읽으므로 모든 곳에서 사용할 수 있으며, 한 계정에서 변경한 내용은 다음 세션 시작 시 다른 계정에서도 반영됩니다. 예외는 [계정을 개별로 유지](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)하는 경우입니다.

### 두 계정의 Claude Code 세션과 기억을 개별로 유지할 수 있나요?

네. 환경설정 창 → Accounts에서 **Keep sessions and setup separate from my other accounts**를 체크하거나 `claude-multi-desktop separate Work`를 실행하면 해당 계정은 자체 세션, 기억, 기술, `CLAUDE.md`, 설정 및 MCP 서버를 사용합니다. 체크를 해제하거나 `share Work`를 실행하면 다시 공유됩니다. [자세한 내용](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)

### 다른 Claude 계정의 Claude Code 세션끼리 서로 대화할 수 있나요?

예, 두 계정 모두에서 Claude Code를 공유하는 경우 가능합니다. 세션의 이름은 주소 역할을 합니다: 한 계정의 세션 이름(메뉴 바 또는 `claude-multi-desktop peers`에서)을 복사한 후 다른 계정의 세션에 메시지를 보내거나 작업을 인계하라고 요청하세요. Claude Code의 `ListAgents` 및 `SendMessage` 도구를 사용하며, 답장은 자동으로 돌아옵니다. 자세한 내용은 [계정 간 세션 통신](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#sessions-talk-across-accounts)을 참조하세요.

### 터미널이 필요할까요?

Mac에서는 필요 없습니다. Mac용 설치 프로그램과 디스크 이미지에 포함된 메뉴 바 앱([설치 가이드](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) 참조)은 계정 이름을 지정하고 아이콘 스타일을 선택하여 계정 창을 열고, 환경설정 창에서 계정 이름 변경, 아이콘 및 색상 수정 또는 계정 삭제가 가능합니다. 명령줄에서는 동일한 작업을 수행할 수 있으며 스크립트로 자동화할 수도 있습니다. Windows와 Linux에서는 한 번의 명령으로 계정을 추가한 후 메뉴에서 열 수 있습니다.

### 열려 있는 창에 일반 Claude 아이콘이 표시되는 이유는 무엇입니까?

사용자 정의 아이콘은 런처에 속합니다. 창이 열리면 Dock이나 작업 표시줄의 아이콘과 이름은 Claude에서 가져오며, 이 도구는 Claude를 수정하지 않습니다. 각 런처는 고유한 아이콘을 가지고 있으므로 계정을 런처에서 시작하세요.

### 런처가 열리지 않습니다. 무슨 일이 발생한 건가요?

런처는 생성 시 Claude.app의 위치를 기억합니다. Claude.app을 이동하거나 다른 위치에 재설치하면 `list`에서 해당 런처가 `broken`으로 표시되며 `claude-multi-desktop doctor --fix`로 새로운 위치로 재지정할 수 있습니다. 로그인 및 채팅은 영향을 받지 않습니다.

### Claude를 수정, 복사 또는 재서명하나요?

아니요. 런처는 이미 설치된 Claude를 공개 Electron 플래그로 열기만 할 뿐입니다. 각 계정의 Claude는 자체 업데이트가 계속 작동합니다.

### 계정을 제거하거나 제거하려면 어떻게 하나요?

메뉴 바 앱에서 Settings → Accounts를 열고, 계정을 선택한 뒤 **Remove Account…**를 선택하세요. 실수로 로그인한 계정을 삭제하려면 *Also delete its sign-in and chats on this Mac*에 체크하세요. 터미널(Terminal)에서 `claude-multi-desktop remove Work`를 입력하면 런처가 삭제되며, `remove Work --delete-data`를 입력하면 해당 계정의 폴더까지 삭제됩니다. 도구를 제거하려면 런처를 삭제한 다음, 설치한 방식에 따라 명령어를 제거하세요 (예: `brew uninstall claude-multi-desktop`; Mac 설치 프로그램의 제거 단계는 [설치](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) 섹션에 있습니다). 첫 번째 계정은 절대 영향을 받지 않습니다.

### Anthropic의 공식 도구인가요?

아니요. 이 프로젝트는 독립적인 오픈소스 프로젝트이며, Anthropic과 관련이 없거나 Anthropic의 지원을 받지 않습니다. "Claude"는 Anthropic의 상표입니다. 로그인하는 각 계정은 여전히 Anthropic의 이용 약관에 따라야 합니다. [면책 조항](#면책-조항)을 참조하세요.

</details>

## 면책 조항

claude-multi-desktop은 독립적인 오픈소스 프로젝트입니다. Anthropic과 제휴, 승인 또는 지원을 받지 않습니다. "Claude"와 "Claude Desktop"은 Anthropic의 상표입니다.

**의도된 사용.** 이 도구는 [누구를 위한가](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for)에서 설명한 대로 개인용과 업무용 Claude 계정을 동시에 열어 두는 한 명의 사용자를 위해 만들어졌습니다. 다른 용도(예: 다른 종류의 프로필 실행)는 의도된 사용 범위를 벗어난 것이며, 완전히 사용자 본인의 책임입니다.

**허용되는 사용.** 이 도구는 합법적인 목적으로 사용하고, 자신이 사용할 권리가 있는 Claude 계정에서만 사용하세요. 다음 경우에 사용하지 마세요:

- 사용량 할당량을 남용하는 경우, 즉 사용 한도, 요청 한도 또는 요금제 제한을 우회, 다중 계정 활용, 공유 또는 연장하는 행위(예: 한 계정의 한도를 초과한 후 다른 계정으로 전환하여 계속 작업하는 경우). 이 프로젝트는 그러한 용도를 지원하지 않습니다.
- 다른 사람과 계정 또는 로그인을 공유하거나, 자신의 계정이 아닌 계정을 사용하는 경우
- Anthropic의 소비자 약관, 상업 약관, 사용 정책 또는 고용주의 규칙에서 허용하지 않는 모든 경우

계정 사용 방식은 사용자 본인의 책임입니다. Anthropic은 약관을 위반한 계정을 제한하거나 폐쇄할 수 있으며, 이 프로젝트의 작성자는 그러한 결과나 프로젝트 사용으로 인한 기타 모든 결과에 대해 어떠한 책임도 지지 않습니다. 소프트웨어는 "있는 그대로" 제공되며, 어떠한 종류의 보증도 없습니다([LICENSE](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE) 참조).

## 개발

`bash tests/test.sh`는 임시 홈 폴더에서 가짜 Claude.app을 사용하여 테스트를 실행합니다. 테스트는 런처 생성, 목록 확인, 복구, 삭제, 아이콘 및 plist 확인, 가짜 Claude 프로세스 종료, 계정과 가짜 세션 매핑을 수행하며, 실제 Claude는 열지 않습니다. `tests/test_linux.sh`와 `tests/test_windows.ps1`은 각각 Linux와 Windows에서 동일한 작업을 수행합니다. CI는 이 세 스크립트와 ShellCheck을 함께 실행합니다. `tests/real_linux.sh`와 `tests/real_windows.ps1`은 CI에서 실제 Claude Desktop과 함께 실행되지만 로그인은 하지 않습니다. 상단의 데모는 [`demo/demo.html`](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/demo/demo.html)에서 가져오며, `python3 demo/render.py`로 재구축됩니다.

[변경 로그](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md) · [MIT 라이선스](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)
