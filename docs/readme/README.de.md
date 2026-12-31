# claude-multi-desktop

<!-- languages -->
[English](https://github.com/jackson-cmd/claude-multi-desktop#readme) | [简体中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-CN.md) | [繁體中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-TW.md) | [日本語](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ja.md) | [한국어](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ko.md) | [Español](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.es.md) | [Français](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.fr.md) | **Deutsch** | [Português](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.pt-BR.md)
<!-- /languages -->

Diese Seite ist eine Übersetzung. Das [englische README](https://github.com/jackson-cmd/claude-multi-desktop#readme) ist die Referenz.

**Führe mehrere Claude Desktop-Konten gleichzeitig auf macOS, Windows und Linux aus.** Jedes Fenster behält seine eigene Anmeldung. Für Claude Code wählst du pro Konto. Gemeinsame Konten nutzen eine Claude-Code-Einrichtung, und ihre Sitzungen können miteinander kommunizieren. Ein eigenständiges Konto hat eigene Sitzungen, Speicher, Skills und `CLAUDE.md`. Auf einem Mac zeigt zudem eine kostenlose Menüleisten-App die Nutzung jedes Kontos live an und aktualisiert Claude für alle mit einem Klick.

<p>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-macos.de.svg" alt="Download für macOS" height="44"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop-setup.cmd"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-windows.de.svg" alt="Download für Windows" height="44"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.deb"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-linux.de.svg" alt="Download für Linux" height="44"></a>
</p>

- **macOS:** Öffne das Disk-Image (.dmg), ziehe **Claude Multi Desktop Bar** in den Ordner „Programme“ und öffne es. Im Einstellungen-Fenster fügst du deine Konten hinzu.
- **Windows:** Doppelklicke auf die Datei und gib einen Namen für das neue Konto ein, z. B. Work. **Claude Work** wird mit einer eigenen Anmeldung geöffnet.
- **Linux** (Ubuntu und Debian): Öffne die `.deb`-Datei, um sie zu installieren, und führe dann `claude-multi-desktop add Work` aus.

Du benötigst [Claude Desktop](https://claude.ai/download). macOS fragt einmal, bevor die App geöffnet wird: [was du anklickst](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#if-macos-blocks-the-app-or-installer). Wenn Windows *Windows protected your PC* anzeigt, klicke auf **More info** und dann auf **Run anyway**.

Ein Skript für jedes System, ohne weitere Installation. Es ändert Claude niemals.

> **Inoffiziell, nur für legitime Nutzung.** Es ist für eine Person mit einem privaten und einem Arbeits-Konto für Claude gedacht (siehe [für wen es ist](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for)). Nutze es nicht, um Nutzungslimits zu umgehen oder Konten zu teilen; die Nutzung mehrerer Konten zur Missachtung von Nutzungsquoten wird nicht unterstützt. Siehe den [Haftungsausschluss](#haftungsausschluss).

[**Anleitung: Verwendung**](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) · [Website](https://jackson-cmd.github.io/claude-multi-desktop/de/) · [Umfassender Leitfaden](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md) · [Was getestet wurde](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-has-been-tested) · [Andere Tools](#andere-tools) · [FAQ](#häufig-gestellte-fragen) · [Änderungsprotokoll](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md)

[![tests](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml/badge.svg)](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)

<p align="center"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/demo.gif" alt="Eine 75-Sekunden-Demo: claude-multi-desktop add Work erstellt einen Starter; die Konten Work und Personal öffnen sich in zwei Fenstern, jeweils mit eigener Anmeldung und gemeinsamem ~/.claude; der Name einer Claude-Code-Sitzung im Work-Konto wird aus der Menüleiste kopiert und in eine Sitzung im Personal-Konto eingefügt, das fragt, wo es aufgehört hat, und übernimmt die Arbeit; ein Kontrollkästchen in den Einstellungen hält das Work-Konto dann eigenständig, und aus dem einen gemeinsamen Ordner werden zwei, ~/.claude-work für Work und ~/.claude für die anderen; das Menüleisten-Element zeigt die Nutzung jedes Kontos an und bietet ein One-Click-Update für Claude; im Einstellungen-Fenster wird ein strenges Nutzungslimit für das Work-Konto festgelegt, und wenn es erreicht ist, erscheint ein Fenster mit einer Meldung und die Claude-Code-Sitzungen pausieren, bis sie über die Menüleiste oder mit einem Tastenkürzel wieder aufgenommen werden. Die Konten und Zahlen sind Beispiele." width="860"></p>

## Schnellstart

Die Download-Buttons oben sind der schnellste Weg. Um den Befehl stattdessen in einem Terminal zu installieren:

**macOS**

```bash
brew install jackson-cmd/tap/claude-multi-desktop
```

**Windows 10 und 11**, in PowerShell; öffne danach ein neues Terminal:

```powershell
irm https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.ps1 -OutFile "$env:TEMP\claude-multi-desktop.ps1"
powershell -ExecutionPolicy Bypass -File "$env:TEMP\claude-multi-desktop.ps1" install
```

**Linux**; melde dich ab und wieder an, wenn der Befehl danach nicht gefunden wird:

```bash
mkdir -p ~/.local/bin
curl -fsSL https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop -o ~/.local/bin/claude-multi-desktop
chmod +x ~/.local/bin/claude-multi-desktop
```

Dann auf jedem System:

```bash
claude-multi-desktop add Work            # a launcher called "Claude Work" with its own sign-in
claude-multi-desktop open Work           # opens a second Claude window; log in with your other account's email
claude-multi-desktop add Main --default  # a launcher for the account you already use
```

Du hast jetzt **Claude Work** und **Claude Main** zusammen mit deinen anderen Apps: in Spotlight und Launchpad auf dem Mac, im Startmenü unter Windows, im Anwendungsmenü unter Linux. Klicke auf das Konto, das du öffnen möchtest; beide bleiben nebeneinander geöffnet. Wenn ein anderes Konto bereits geöffnet ist, bringt das normale Claude-Symbol nur dessen Fenster nach vorne. Nutze also **Claude Main**, um dein erstes Konto zu öffnen. Jedes Konto meldet sich einmal in seinem eigenen Fenster an und bleibt danach angemeldet. Melde dich mit deiner E-Mail-Adresse an, nicht mit „Weiter mit Google“. Claude sendet dir einen Link per E-Mail: Öffne ihn auf deinem Handy und gib den dort angezeigten Code in das Fenster des Kontos ein. Wenn du den Link oder die Google-Anmeldung auf diesem Computer anklickst, kann er in einem anderen Kontenfenster landen.

Neu dabei? Auf einem Mac führt dich das [Handbuch](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) von der Installation bis zum zweiten Konto und zur täglichen Nutzung, Schritt für Schritt mit Abbildungen. Was auf den anderen Systemen anders ist, findest du unter [Windows und Linux](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux).

Lieber klicken als tippen? Auf einem Mac fügt `claude-multi-desktop bar --install` die [Menüleisten-App](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) hinzu, deren Einstellungen-Fenster Konten hinzufügt, umbenennt, anpasst und entfernt. Kein Homebrew? [Lade das Disk-Image (.dmg)](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg) herunter und ziehe die App in den Ordner „Programme“ oder sieh dir [Installation](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) für die anderen Methoden an: ein Installationsprogramm (.pkg) für den Mac (fügt auch den Befehl hinzu), PyPI und ein Claude-Code-Plugin.

## Warum es anders ist

Hier entscheidest du selbst. Die Anmeldungen sind immer eigenständig, und pro Konto gibt es eine Checkbox, die festlegt, ob dessen Claude Code gemeinsam oder eigenständig ist.

- **Gemeinsam: eine Claude-Code-Einrichtung für alle Konten.** Das ist die Standardeinstellung. Skills, `CLAUDE.md`, Speicher und MCP-Server, die in einem Konto eingerichtet sind, funktionieren in allen, weil jedes Konto dieselbe `~/.claude` liest. [Was gemeinsam genutzt wird →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-is-shared-and-what-is-not)
- **Eigenständig: ein eigenes Claude Code.** Aktiviere das Kontrollkästchen, und das Konto erhält eigene Sitzungen, Speicher, Skills, `CLAUDE.md`, Einstellungen und MCP-Server, sodass seine Arbeit ab dann in diesem Konto bleibt. Frühere Sitzungen werden mitgenommen, und du kannst jederzeit zurückwechseln. [Anleitung →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **Sitzungen kommunizieren über gemeinsame Konten hinweg.** Der Name einer Sitzung ist ihre Adresse: Kopiere den Namen einer Claude-Code-Sitzung aus einem Konto, gib ihn einer Sitzung in einem anderen Konto, und diese Sitzung sendet Nachrichten mit den integrierten Tools `ListAgents` und `SendMessage` von Claude Code, um z. B. deren Arbeit zu übernehmen. [Anleitung →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address)
- **Eine kostenlose Menüleisten-App auf macOS.** Echtzeit-Anzeige der 5-Stunden- und Wochen-Nutzungslimits aller Konten mit Reset-Zeiten; Wechsel zwischen Konten; ein Klick, um ein heruntergeladenes Claude-Update für alle Konten zu installieren; sowie ein Einstellungen-Fenster zum Umbenennen, Neugestalten, Neuordnen oder Entfernen von Konten. Kein Lizenzschlüssel, keine Testversion, kein Konto. [Menüleiste →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar)
- **Claude bleibt unverändert.** Jeder Starter öffnet das bereits vorhandene Claude mit dem öffentlichen `--user-data-dir`-Flag von Electron: Es wird keine Kopie von Claude erstellt, nichts neu signiert und nichts im Hintergrund ausgeführt, und Claudes eigene Updates erreichen alle Konten. [Funktionsweise →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#how-it-works)

## Was du tun kannst

Die Menüleisten-App und deren Einstellungen sind für macOS. Die Befehle funktionieren auf jedem System, außer `update` und `bar`.

| Du möchtest | Beginnen mit | Anleitung |
|---|---|---|
| Ein weiteres Konto in einem eigenen Fenster öffnen | `claude-multi-desktop add Work` | [Befehle](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| Nutzung jedes Kontos anzeigen und Konten über die Menüleiste wechseln | Claude Multi Desktop Bar | [Menüleisten-App](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| Arbeit an eine Claude-Code-Sitzung in einem anderen Konto übergeben | Namen kopieren (Menüleiste oder `claude-multi-desktop peers`), dann Claude Code fragen | [Sitzungen über Konten hinweg](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address) |
| Festlegen, ob ein Konto seine Claude-Code-Einrichtung mit anderen teilt oder eigenständig behält | Einstellungen → Accounts → Claude Code oder `claude-multi-desktop separate Work` / `share Work` | [eigenständige Konten](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate) |
| Ein Claude-Update installieren, während mehrere Konten geöffnet sind | `claude-multi-desktop update` | [Claude Desktop aktualisieren](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#updating-claude-desktop) |
| Warnung erhalten, bevor ein Konto sein Nutzungslimit erreicht, oder seine Claude-Code-Sitzungen bei einem selbst festgelegten Limit pausieren | Einstellungen → Accounts → Usage limits | [Nutzungslimits](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#usage-limits) |
| Das Menüleisten-Menü aus jeder App öffnen | Einstellungen → General → Shortcut | [Menüleisten-App](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| Anzeigen, welche Konten geöffnet sind und deren erfasste Nutzung | `claude-multi-desktop status` | [Befehle](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| Jeden Starter mit eigenem Symbol und Namen versehen oder diese später ändern | Einstellungen → Accounts oder `claude-multi-desktop add Work --icon claude` | [Symbole und Namen](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#icons-and-names) |
| Alles ohne Terminal erledigen | die Menüleisten-App (Installationsprogramm (.pkg), Disk-Image (.dmg) oder `bar --install`) | [Installation](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) |
| Einen Starter reparieren, nachdem Claude.app verschoben wurde | `claude-multi-desktop doctor --fix` | [Befehle](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| Ein Konto entfernen oder ein versehentlich angemeldetes Konto löschen | Einstellungen → Accounts → Remove Account… oder `claude-multi-desktop remove Work --delete-data` | [Befehle](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |

## Was gibt es Neues

- **0.2.0** · **Windows und Linux**: die gleichen Befehle, mit jedem Konto im Startmenü oder im Anwendungsmenü. [Windows und Linux →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux)
- **0.1.8** · **Gemeinsam oder eigenständig, deine Wahl für jedes Konto**: ein Kontrollkästchen in Settings → Accounts gibt einem Konto eigene Sitzungen, Memory, Skills, `CLAUDE.md` und MCP-Server, beginnend mit einer Kopie deiner Daten. Deaktiviere es, um sie wieder gemeinsam zu nutzen. [Eigenständige Konten →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **0.1.7** · **Erkenne, wenn Claude Code eine neue Anmeldung benötigt**: die Menüleiste wird rot, wenn claude.ai aufhört, dem Claude Code eines Kontos seinen Token zu geben; es wird angezeigt, ob du dich erneut anmelden oder Claude bestätigen sollst, und es öffnet sich eine neue Code-Sitzung, sobald du dich angemeldet hast. Ein Konto, das Claude für ein Update geschlossen hat, öffnet sich wieder. [Anmeldungen →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#when-claude-code-asks-you-to-sign-in-again)

Jede Version ist im [Änderungsprotokoll](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md) dokumentiert.

## Andere Tools

Mehrere kostenlose Tools führen mehrere Claude Desktop-Konten aus. Sie treffen unterschiedliche Entscheidungen, und welches am besten passt, hängt davon ab, was du gemeinsam nutzen möchtest.

| Tool | Approach | Pick it when | Downside |
|---|---|---|---|
| **claude-multi-desktop** (dieses) | Ein Skript für macOS, Windows und Linux sowie eine kostenlose Menüleisten-App auf macOS; eigenständige Anmeldungen; jedes Konto nutzt gemeinsam ein `~/.claude` oder hat sein eigenes | du pro Konto zwischen einer gemeinsamen Claude-Code-Einrichtung mit Sitzungen, die zwischen Konten kommunizieren, und einer eigenständigen wählen möchtest und auf einem Mac zudem Live-Nutzung sowie Updates per Klick in der Menüleiste ohne Kosten haben willst | Ein geöffnetes Fenster zeigt das normale Claude-Symbol; auf einem Mac schließt ein Update von Claude alle Konten kurz (sie öffnen sich automatisch neu); die Live-Nutzung liest die gespeicherte Anmeldung jedes Kontos, daher fragt macOS einmal nach dem Schlüsselbund-Zugriff |
| [claude-multiprofile](https://github.com/jmdarre-v/claude-multiprofile) | npm-Tool; eigenständige Desktop- und Claude-Code-Profile, ein `doctor`-Befehl | du jedes Konto von Anfang an isoliert haben möchtest, inklusive Claude Code | Benötigt Node.js; eine zu einem Profil hinzugefügte Fähigkeit muss in die anderen kopiert oder verlinkt werden |
| [claude-fix](https://github.com/sarhej/claude-fix) | Shell-Skript mit isolierten Startern und einem optionalen Anmeldungs-Router | du isolierte Starter möchtest, die über Homebrew installiert werden | Ein geöffnetes Fenster zeigt das normale Claude-Symbol im Dock; Anmeldungs-Links können das falsche Fenster erreichen, wenn der Router nicht aktiv ist |
| [Duplex](https://github.com/bnimit/duplex) | SwiftUI-App für beliebige Electron-Apps | du eine GUI und andere Electron-Apps nutzen möchtest | Nur die erste Kopie ist kostenlos, weitere benötigen eine Lizenz für 9 $; jede Kopie wird auf deinem Mac neu signiert und speichert ihre Anmeldung unter einem festen Schlüssel statt im macOS-Schlüsselbund |
| [claude-desktop-twins](https://github.com/dakiquang/claude-desktop-twins) | Bash-CLI über Homebrew, das pro Konto eine neu signierte Kopie von Claude.app mit eigener Bundle-ID erstellt; eine kostenpflichtige Menüleisten-App (Premium) zusätzlich | du jedes Konto als eigene Mac-App mit eigenem Dock-Symbol, Cmd-Tab-Eintrag und Benachrichtigungen haben möchtest | Die Kopien aktualisieren sich in der kostenlosen CLI nicht selbst, du musst jede nach einem Claude-Update neu erstellen; Passkeys funktionieren in den Kopien nicht; Menüleiste, Nutzung pro Konto und Ein-Klick-Updates sind in Premium (9,99 $) enthalten, dessen Nutzungsaktualisierungen über Claude Code laufen und einen kleinen Teil des Nutzungslimits verbrauchen |
| [claude-desktop-clone](https://github.com/vodongha/claude-desktop-clone) | PowerShell für Windows; Profile teilen sich standardmäßig Claude Code | du nur Windows nutzt | Cowork läuft nur in einem Profil gleichzeitig |

## Häufig gestellte Fragen

<details>
<summary>Zwei Konten gleichzeitig, gemeinsame Skills und <code>CLAUDE.md</code>, Sitzungen über Konten hinweg, Terminal, das Dock-Symbol, defekte Starter, Deinstallation und ob dies offiziell ist</summary>

### Wie nutze ich zwei Claude-Konten gleichzeitig?

Führe `claude-multi-desktop add Work` aus, öffne **Claude Work** und melde dich mit der E-Mail-Adresse des zweiten Kontos an. Öffne den per E-Mail erhaltenen Link auf deinem Handy und gib den dort angezeigten Code in das Claude Work-Fenster ein. Dein erstes Konto bleibt in seinem eigenen Fenster aktiv, und beide bleiben nebeneinander geöffnet.

### Wie nutze ich zwei Claude Desktop-Konten unter Windows?

Führe die [Installationszeilen](#schnellstart) in PowerShell aus, öffne ein neues Terminal und führe `claude-multi-desktop add Work` aus. Claude Work befindet sich dann im Startmenü und öffnet sich in einem eigenen Fenster mit eigener Anmeldung. Es funktioniert unter Windows 10 und 11. Die Menüleisten-App, Live-Nutzung und Ein-Klick-Updates sind nur für macOS verfügbar. [Schritt-für-Schritt-Anleitung](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-windows.html)

### Wie nutze ich zwei Claude Desktop-Konten unter Linux?

Führe die [Installationszeilen](#schnellstart) in einem Terminal aus, dann `claude-multi-desktop add Work`. Claude Work erscheint dann im Anwendungsmenü und öffnet sich in einem eigenen Fenster mit eigener Anmeldung. Getestet wurde es auf Ubuntu 22.04 und 24.04 mit Claude Desktop aus dem Paket von Anthropic. Die Menüleisten-App, Live-Nutzung und Ein-Klick-Updates gibt es nur für macOS. [Schritt-für-Schritt-Anleitung](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-linux.html)

### Warum öffnet sich beim zweiten Start von Claude nur dasselbe Fenster erneut?

Claude Desktop erlaubt nur eine laufende Instanz pro Datenordner. Ein Starter aus diesem Tool startet Claude mit einem anderen Datenordner, sodass ein zweites, unabhängiges Fenster geöffnet wird.

### Funktionieren meine Claude-Code-Skills, `CLAUDE.md` und MCP-Server in jedem Konto?

Ja. Jedes Konto liest dasselbe `~/.claude`, sodass alle überall verfügbar sind und eine Änderung in einem Konto bei den anderen beim nächsten Start einer Sitzung angezeigt wird. Die Ausnahme ist ein Konto, das du [eigenständig hältst](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate).

### Kann ich die Claude-Code-Sitzungen und den Speicher von zwei Konten getrennt halten?

Ja. Aktiviere in Settings → Accounts das Kontrollkästchen **Keep sessions and setup separate from my other accounts** oder führe `claude-multi-desktop separate Work` aus. Das Konto hat dann seine eigenen Sitzungen, den eigenen Speicher, eigene Skills, die eigene `CLAUDE.md`, eigene Einstellungen und eigenen MCP-Server. Deaktiviere das Häkchen oder führe `share Work` aus, um sie wieder gemeinsam zu nutzen. [Details](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)

### Können Claude-Code-Sitzungen in verschiedenen Claude-Konten miteinander kommunizieren?

Ja, wenn beide Konten die Claude-Code-Einrichtung gemeinsam nutzen. Der Name einer Sitzung ist ihre Adresse: Kopiere den Namen einer Sitzung in einem Konto (aus der Menüleiste oder `claude-multi-desktop peers`) und bitte eine Sitzung in einem anderen Konto, ihr eine Nachricht zu senden oder ihre Arbeit zu übernehmen. Dabei werden die Tools `ListAgents` und `SendMessage` von Claude Code verwendet, und Antworten kommen automatisch zurück. Siehe [Sitzungen kommunizieren über Konten hinweg](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#sessions-talk-across-accounts).

### Brauche ich das Terminal?

Auf einem Mac nein. Die Menüleisten-App (im macOS-Installationsprogramm und im Disk-Image, siehe [Installation](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)) fügt ein Konto mit Namen und Symbolstil hinzu und öffnet dessen Fenster; im Einstellungen-Fenster kannst du es umbenennen, Symbol und Farbe ändern oder entfernen. Die Befehlszeile macht dasselbe und ermöglicht zusätzlich die Skriptsteuerung. Unter Windows und Linux fügst du ein Konto mit einem Befehl hinzu und öffnest es dann über das Menü.

### Warum zeigt ein geöffnetes Fenster das normale Claude-Symbol?

Das benutzerdefinierte Symbol gehört zum Starter. Sobald ein Fenster geöffnet ist, stammen dessen Symbol und Name im Dock oder in der Taskleiste von Claude, und dieses Tool ändert Claude nie. Starte Konten über die Starter, die eigene Symbole haben.

### Ein Starter öffnet nicht mehr. Was ist passiert?

Ein Starter merkt sich, wo sich Claude.app befand, als du ihn erstellt hast. Wenn du Claude.app verschiebst oder an einem anderen Ort neu installierst, zeigt `list` den Starter als `broken` an, und `claude-multi-desktop doctor --fix` richtet ihn auf den neuen Speicherort aus. Anmeldungen und Chats bleiben unverändert.

### Ändert dies Claude, kopiert es oder signiert es neu?

Nein. Starter öffnen nur das bereits installierte Claude mit einem öffentlichen Electron-Flag. Claudes eigene Updates funktionieren weiterhin für jedes Konto.

### Wie entferne ich ein Konto oder deinstalliere das Programm?

Öffne in der Menüleisten-App Settings → Accounts, wähle das Konto aus und klicke auf **Remove Account…**; setze ein Häkchen bei *Also delete its sign-in and chats on this Mac*, um ein Konto zu entfernen, bei dem du dich versehentlich angemeldet hast. Im Terminal löscht `claude-multi-desktop remove Work` den Starter, und `remove Work --delete-data` löscht zusätzlich den Ordner dieses Kontos. Um das Tool zu deinstallieren, entferne deine Starter und lösche anschließend den Befehl so, wie du ihn installiert hast (zum Beispiel `brew uninstall claude-multi-desktop`; die Schritte für das Mac-Installationsprogramm findest du unter [Install](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)). Dein erstes Konto wird dabei nie verändert.

### Ist dies ein offizielles Tool von Anthropic?

Nein. Es ist ein unabhängiges Open-Source-Projekt und steht in keiner Verbindung zu Anthropic oder wird von diesem unterstützt. „Claude“ ist eine Marke von Anthropic. Jedes Konto, bei dem du dich anmeldest, unterliegt weiterhin den Nutzungsbedingungen von Anthropic; siehe den [Haftungsausschluss](#haftungsausschluss).

</details>

## Haftungsausschluss

claude-multi-desktop ist ein unabhängiges Open-Source-Projekt. Es steht in keiner Verbindung zu Anthropic, wird nicht von Anthropic unterstützt oder empfohlen. "Claude" und "Claude Desktop" sind Marken von Anthropic.

**Beabsichtigte Nutzung.** Das Tool ist für eine Person gedacht, die ein persönliches und ein Arbeits-Konto von Claude gleichzeitig offen hält, wie in [Für wen es gedacht ist](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for) beschrieben. Jede andere Nutzung, z. B. das Ausführen anderer Arten von Profilen, liegt außerhalb des vorgesehenen Verwendungszwecks und geschieht auf eigenes Risiko.

**Zulässige Nutzung.** Verwende dieses Tool nur für legitime Zwecke und nur mit Claude-Konten, zu deren Nutzung du berechtigt bist. Nutze es nicht:

- um Nutzungslimits zu missbrauchen, also um Nutzungslimits, Ratenlimits oder Planbeschränkungen zu umgehen, zu sammeln, zu bündeln oder zu verlängern, zum Beispiel durch Wechsel zu einem anderen Konto, um nach Erreichen des Limits weiterzuarbeiten. Dieses Projekt unterstützt eine solche Nutzung nicht;
- um Konten oder Anmeldungen mit anderen Personen zu teilen oder Konten zu nutzen, die dir nicht gehören;
- für alles, was gegen die Consumer Terms, Commercial Terms oder die Nutzungsrichtlinien von Anthropic oder gegen die Regeln deines Arbeitgebers verstößt.

Du bist selbst für die Nutzung deiner Konten verantwortlich. Anthropic kann Konten einschränken oder sperren, die gegen seine Nutzungsbedingungen verstoßen, und die Autoren dieses Projekts übernehmen keine Verantwortung dafür oder für sonstige Folgen der Nutzung. Die Software wird „wie sie ist“ bereitgestellt, ohne Gewährleistung irgendwelcher Art (siehe [LICENSE](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)).

## Entwicklung

`bash tests/test.sh` führt die Tests in einem temporären Benutzerordner mit einer Ersatzversion von Claude.app aus. Die Tests erstellen, listen, reparieren und entfernen Starter, prüfen das Symbol und die plist, beenden Ersatz-Claude-Prozesse und ordnen gefälschte Sitzungen Konten zu, ohne jemals Claude zu öffnen. `tests/test_linux.sh` und `tests/test_windows.ps1` machen dasselbe unter Linux und Windows. CI führt alle drei Tests zusammen mit ShellCheck aus. `tests/real_linux.sh` und `tests/real_windows.ps1` laufen in CI mit dem echten Claude Desktop, aber ohne Anmeldung. Die Demo oben stammt aus [`demo/demo.html`](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/demo/demo.html) und wird mit `python3 demo/render.py` neu erstellt.

[Änderungsprotokoll](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md) · [MIT-Lizenz](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)
