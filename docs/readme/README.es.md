# claude-multi-desktop

<!-- languages -->
[English](https://github.com/jackson-cmd/claude-multi-desktop#readme) | [简体中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-CN.md) | [繁體中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-TW.md) | [日本語](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ja.md) | [한국어](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ko.md) | **Español** | [Français](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.fr.md) | [Deutsch](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.de.md) | [Português](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.pt-BR.md)
<!-- /languages -->

Esta página es una traducción. El [README en inglés](https://github.com/jackson-cmd/claude-multi-desktop#readme) es la referencia.

**Ejecuta varias cuentas de Claude Desktop al mismo tiempo en macOS, Windows y Linux.** Cada ventana mantiene su propio inicio de sesión. Para Claude Code, eliges por cuenta: las cuentas compartidas usan una misma configuración y sus sesiones pueden comunicarse entre sí. Una cuenta independiente tiene sus propias sesiones, memoria, habilidades y `CLAUDE.md`. En Mac, un elemento gratuito en la barra de menú muestra el uso en tiempo real de cada cuenta y actualiza Claude para todas con un solo clic.

<p>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-macos.es.svg" alt="Descargar para macOS" height="32"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop-setup.cmd"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-windows.es.svg" alt="Descargar para Windows" height="32"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.deb"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-linux.es.svg" alt="Descargar para Linux" height="32"></a>
</p>

- **macOS:** abre la imagen de disco (.dmg), arrastra **Claude Multi Desktop Bar** a Aplicaciones y ábrela. Su ventana de configuración añade tus cuentas.
- **Windows:** haz doble clic en el archivo e introduce un nombre para la nueva cuenta, como Work. Se abre **Claude Work** con su propio inicio de sesión.
- **Linux** (Ubuntu y Debian): abre el `.deb` para instalarlo y luego ejecuta `claude-multi-desktop add Work`.

Necesitas [Claude Desktop](https://claude.ai/download). macOS pregunta una vez antes de abrir la app: [dónde hacer clic](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#if-macos-blocks-the-app-or-installer). Si Windows muestra *Windows protegió tu PC*, haz clic en **More info** y luego en **Run anyway**.

Un script para cada sistema, sin nada más que instalar. Nunca modifica Claude.

> **No oficial, solo para uso legítimo.** Está diseñado para una persona con una cuenta personal y otra de trabajo de Claude (consulta [para quién es](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for)). No lo uses para eludir límites de uso ni para compartir cuentas; usar varias cuentas para abusar de las cuotas de uso no está permitido. Consulta el [descargo de responsabilidad](#aviso-legal).

[**Manual: cómo usarlo**](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) · [Sitio web](https://jackson-cmd.github.io/claude-multi-desktop/es/) · [Guía completa](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md) · [Qué se ha probado](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-has-been-tested) · [Otras herramientas](#otras-herramientas) · [Preguntas frecuentes](#preguntas-frecuentes) · [Registro de cambios](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md)

[![tests](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml/badge.svg)](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)

<p align="center"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/demo.gif" alt="Una demostración de 75 segundos: claude-multi-desktop add Work crea un lanzador; las cuentas Work y Personal se abren en dos ventanas, cada una con su propio inicio de sesión, compartiendo un ~/.claude; el nombre de una sesión de Claude Code en la cuenta Work se copia desde la barra de menú y se pega en una sesión de la cuenta Personal, que pregunta dónde se quedó y retoma su trabajo; una casilla en Settings mantiene la cuenta Work independiente, y la única carpeta compartida se convierte en dos, ~/.claude-work para Work y ~/.claude para las demás; el elemento de la barra de menú muestra el uso de cada cuenta y ofrece una actualización de Claude con un clic; en Settings se establece un límite de uso estricto para la cuenta Work, y al alcanzarlo una ventana lo indica y sus sesiones de Claude Code se pausan, hasta que se reanudan desde el menú, abiertas con un atajo de teclado. Las cuentas y cifras son ejemplos." width="860"></p>

## Inicio rápido

Los botones de descarga en la parte superior son la forma más rápida. Para instalar el comando en una terminal en su lugar:

**macOS**

```bash
brew install jackson-cmd/tap/claude-multi-desktop
```

**Windows 10 y 11**, en PowerShell; abre un nuevo terminal después:

```powershell
irm https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.ps1 -OutFile "$env:TEMP\claude-multi-desktop.ps1"
powershell -ExecutionPolicy Bypass -File "$env:TEMP\claude-multi-desktop.ps1" install
```

**Linux**; cierra la sesión y vuelve a iniciarla si el comando no se encuentra después:

```bash
mkdir -p ~/.local/bin
curl -fsSL https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop -o ~/.local/bin/claude-multi-desktop
chmod +x ~/.local/bin/claude-multi-desktop
```

Luego, en todos los sistemas:

```bash
claude-multi-desktop add Work            # a launcher called "Claude Work" with its own sign-in
claude-multi-desktop open Work           # opens a second Claude window; log in with your other account's email
claude-multi-desktop add Main --default  # a launcher for the account you already use
```

Ahora tienes **Claude Work** y **Claude Main** junto con tus otras apps: en Spotlight y Launchpad en un Mac, en el menú Inicio (Start) en Windows, en el menú de aplicaciones en Linux. Haz clic en la cuenta que quieras usar; ambas permanecen abiertas una al lado de la otra. Mientras otra cuenta está abierta, el icono normal de Claude solo lleva esa ventana al frente, así que usa **Claude Main** para abrir tu primera cuenta. Cada cuenta inicia sesión una vez, en su propia ventana, y permanece conectada después. Inicia sesión con tu dirección de correo electrónico, no con Continuar con Google. Claude envía un enlace por correo: ábrelo en tu teléfono y escribe el código que muestra esa página en la ventana de la cuenta. Si haces clic en el enlace o en el inicio de sesión con Google en este ordenador, puede abrirse en la ventana de otra cuenta.

¿Eres nuevo? En un Mac, el [manual](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) te guía desde la instalación hasta la segunda cuenta y el uso diario, paso a paso, con imágenes. Lo que es diferente en los otros sistemas está en [Windows y Linux](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux).

¿Prefieres hacer clic en lugar de escribir? En un Mac, `claude-multi-desktop bar --install` añade la [aplicación de barra de menú](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar), cuya ventana de configuración permite añadir, renombrar, cambiar el estilo y eliminar cuentas. ¿No usas Homebrew? [Descarga la imagen de disco](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg) y arrastra la app a Aplicaciones, o consulta [Instalar](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) para ver otras opciones: un instalador para Mac (también añade el comando), PyPI y un complemento de Claude Code.

## Por qué es diferente

La mayoría de las otras herramientas eligen por ti. Aquí los inicios de sesión siempre son independientes, y una casilla por cuenta decide si su configuración de Claude Code es compartida o independiente.

- **Compartida: una configuración de Claude Code para todas las cuentas.** Esta es la opción predeterminada. Las habilidades, `CLAUDE.md`, la memoria y los servidores MCP configurados en una cuenta funcionan en todas, porque todas las cuentas leen el mismo `~/.claude`. [Qué se comparte →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-is-shared-and-what-is-not)
- **Independiente: un Claude Code propio.** Marca la casilla y la cuenta obtendrá sus propias sesiones, memoria, habilidades, `CLAUDE.md`, configuraciones y servidores MCP, por lo que, a partir de ese momento, su trabajo permanece en esa cuenta. Sus sesiones anteriores se transfieren, y puedes volver a cambiar en cualquier momento. [Cómo →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **Las sesiones se comunican entre cuentas compartidas.** El nombre de una sesión es su dirección: copia el nombre de una sesión de Claude Code en una cuenta, dáselo a una sesión en otra cuenta y esa sesión se comunicará con ella mediante las herramientas integradas de Claude Code `ListAgents` y `SendMessage`, por ejemplo para hacerse cargo de su trabajo. [Cómo →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address)
- **Una aplicación de barra de menú gratuita en macOS.** Uso de 5 horas y semanal en tiempo real para cada cuenta, con los tiempos de reinicio; cambio entre cuentas; un clic para instalar una actualización de Claude descargada en todas las cuentas; y una ventana de configuración para cambiar el nombre, el estilo, el orden o eliminar cuentas. Sin clave de licencia, período de prueba ni cuenta. [Barra de menú →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar)
- **Claude se mantiene como viene.** Cada lanzador abre el Claude que ya tienes con la bandera pública de Electron `--user-data-dir`: no hace copias de Claude, no vuelve a firmar nada y no ejecuta nada en segundo plano, y las actualizaciones propias de Claude llegan a todas las cuentas. [Cómo funciona →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#how-it-works)

## Qué puedes hacer

La aplicación de barra de menú y su ventana de configuración son para macOS. Los comandos funcionan en todos los sistemas, excepto `update` y `bar`.

| Quieres | Empieza con | Guía |
|---|---|---|
| Abrir otra cuenta en su propia ventana | `claude-multi-desktop add Work` | [comandos](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| Ver el uso de cada cuenta y cambiar de cuenta desde la barra de menú | Claude Multi Desktop Bar | [aplicación de barra de menú](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| Pasar trabajo a una sesión de Claude Code en otra cuenta | copia su nombre (barra de menú o `claude-multi-desktop peers`), luego pídelo a Claude Code | [sesiones entre cuentas](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address) |
| Elegir si una cuenta comparte Claude Code con las demás o mantiene su propia configuración | Settings → Accounts → Claude Code, o `claude-multi-desktop separate Work` / `share Work` | [cuentas independientes](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate) |
| Instalar una actualización de Claude mientras hay varias cuentas abiertas | `claude-multi-desktop update` | [actualizar Claude](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#updating-claude-desktop) |
| Recibir una advertencia antes de que una cuenta se quede sin uso, o pausar sus sesiones de Claude Code al llegar a un límite | Settings → Accounts → Usage limits | [límites de uso](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#usage-limits) |
| Abrir el menú de la barra de menú desde cualquier app | Settings → General → Shortcut | [aplicación de barra de menú](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| Ver qué cuentas están abiertas y su uso registrado | `claude-multi-desktop status` | [comandos](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| Dar a cada lanzador su propio icono y nombre, o cambiarlos después | Settings → Accounts, o `claude-multi-desktop add Work --icon claude` | [iconos y nombres](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#icons-and-names) |
| Hacer todo esto sin Terminal | la aplicación de barra de menú (instalador, imagen de disco (.dmg) o `bar --install`) | [instalar](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) |
| Reparar un lanzador después de que Claude.app se haya movido | `claude-multi-desktop doctor --fix` | [comandos](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| Eliminar una cuenta, o una iniciada por error | Settings → Accounts → Remove Account…, o `claude-multi-desktop remove Work --delete-data` | [comandos](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |

## Novedades

- **0.2.0** · **Windows y Linux**: los mismos comandos, con cada cuenta en el menú Inicio o el menú de aplicaciones. [Windows y Linux →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux)
- **0.1.8** · **Compartida o independiente, tú eliges para cada cuenta**: una casilla en la ventana de configuración → Accounts da a una cuenta sus propias sesiones, memoria, habilidades, `CLAUDE.md` y servidores MCP, comenzando desde una copia de las tuyas. Desmárcala para volver a compartir. [Cuentas independientes →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **0.1.7** · **Saber cuándo Claude Code necesita un nuevo inicio de sesión**: la barra de menú se pone roja cuando claude.ai deja de proporcionar el token de Claude Code a una cuenta, indica si debes iniciar sesión de nuevo o aprobar Claude, y abre una nueva sesión de Code una vez que hayas iniciado sesión. Una cuenta que Claude cerró por una actualización se abre de nuevo. [Inicios de sesión →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#when-claude-code-asks-you-to-sign-in-again)

Cada versión está en el [registro de cambios](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md).

## Otras herramientas

Varias herramientas gratuitas ejecutan más de una cuenta de Claude Desktop. Cada una toma decisiones distintas, y cuál te conviene depende de qué quieras compartir.

| Tool | Approach | Pick it when | Downside |
|---|---|---|---|
| **claude-multi-desktop** (este) | Un script para macOS, Windows y Linux, y un elemento gratuito de la barra de menú en macOS; inicios de sesión independientes; cada cuenta comparte un `~/.claude` o tiene el suyo | quieres elegir por cuenta entre una configuración de Claude Code compartida, con sesiones que se comunican entre cuentas, y una independiente, y en un Mac el uso en tiempo real más actualizaciones con un clic en la barra de menú sin coste | Una ventana abierta muestra el icono normal de Claude; en un Mac, actualizar Claude cierra todas las cuentas por un momento (se vuelven a abrir solas); el uso en tiempo real lee el inicio de sesión guardado de cada cuenta, así que macOS pide una vez acceso al llavero |
| [claude-multiprofile](https://github.com/jmdarre-v/claude-multiprofile) | Herramienta npm; perfiles independientes de Desktop y Claude Code, comando `doctor` | quieres que cada cuenta esté aislada desde el principio, Claude Code incluido | Requiere Node.js; una habilidad añadida a un perfil debe copiarse o vincularse a los demás |
| [claude-fix](https://github.com/sarhej/claude-fix) | Script de shell con lanzadores aislados y un enrutador de inicio de sesión opcional | quieres lanzadores aislados instalados mediante Homebrew | Una ventana abierta muestra el icono normal de Claude en el Dock; los enlaces de inicio de sesión pueden llegar a la ventana equivocada si el enrutador no está activo |
| [Duplex](https://github.com/bnimit/duplex) | Aplicación SwiftUI para cualquier app de Electron | quieres una interfaz gráfica y otras apps de Electron también | Solo la primera copia es gratuita, las demás requieren una licencia de $9; cada copia se vuelve a firmar en tu Mac y guarda su inicio de sesión bajo una clave fija en lugar del llavero de macOS |
| [claude-desktop-twins](https://github.com/dakiquang/claude-desktop-twins) | CLI de Bash mediante Homebrew que crea una copia de Claude.app por cuenta con su propio bundle id; una aplicación de barra de menú de pago (Premium) adicional | quieres que cada cuenta sea su propia app de Mac con su propio icono en el Dock, entrada en Cmd-Tab y notificaciones | Las copias no se actualizan solas en el CLI gratuito, así que debes reconstruir cada una tras una actualización de Claude; los passkeys no funcionan en las copias; la barra de menú, el uso por cuenta y las actualizaciones con un botón están en Premium ($9.99), cuyo uso en tiempo real pasa por Claude Code y consume un poco del límite |
| [claude-desktop-clone](https://github.com/vodongha/claude-desktop-clone) | PowerShell, para Windows; los perfiles comparten Claude Code por defecto | solo usas Windows | Cowork se ejecuta en un solo perfil a la vez |

## Preguntas frecuentes

<details>
<summary>Dos cuentas a la vez, habilidades compartidas y <code>CLAUDE.md</code>, sesiones entre cuentas, Terminal, el icono del Dock, lanzadores rotos, desinstalación y si esto es oficial</summary>

### ¿Cómo uso dos cuentas de Claude al mismo tiempo?

Ejecuta `claude-multi-desktop add Work`, abre **Claude Work** e inicia sesión con la dirección de correo de la segunda cuenta. Abre el enlace enviado por correo en tu teléfono e introduce el código que muestra en la ventana de Claude Work. Tu primera cuenta sigue funcionando en su propia ventana y ambas permanecen abiertas una al lado de la otra.

### ¿Cómo ejecuto dos cuentas de Claude Desktop en Windows?

Ejecuta los [comandos de instalación](#inicio-rápido) en PowerShell, abre una terminal nueva y ejecuta `claude-multi-desktop add Work`. Luego, Claude Work estará en el menú Inicio y se abrirá en su propia ventana con su propio inicio de sesión. Funciona en Windows 10 y 11. La aplicación de barra de menú, el uso en tiempo real y las actualizaciones con un clic son solo para macOS. [Guía paso a paso](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-windows.html)

### ¿Cómo ejecuto dos cuentas de Claude Desktop en Linux?

Ejecuta los [comandos de instalación](#inicio-rápido) en una terminal y luego `claude-multi-desktop add Work`. Claude Work aparecerá entonces en el menú de aplicaciones y se abrirá en su propia ventana con su propio inicio de sesión. Se ha probado en Ubuntu 22.04 y 24.04 con Claude Desktop del paquete de Anthropic. La aplicación de barra de menú, el uso en tiempo real y las actualizaciones con un clic son solo para macOS. [Paso a paso](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-linux.html)

### ¿Por qué al abrir Claude una segunda vez solo vuelve la misma ventana?

Claude Desktop permite una sola copia en ejecución por carpeta de datos. Un lanzador de esta herramienta inicia Claude con una carpeta de datos distinta, por lo que se abre una segunda ventana independiente.

### ¿Funcionan mis habilidades de Claude Code, `CLAUDE.md` y servidores MCP en todas las cuentas?

Sí. Todas las cuentas leen el mismo `~/.claude`, por lo que están disponibles en todas y cualquier cambio realizado en una cuenta aparece en las demás la próxima vez que se inicie una sesión. La excepción es una cuenta que [mantenés separada](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate).

### ¿Puedo mantener las sesiones y la memoria de Claude Code de dos cuentas independientes?

Sí. En Configuración → Accounts, marca **Keep sessions and setup separate from my other accounts** o ejecuta `claude-multi-desktop separate Work`. La cuenta tendrá entonces sus propias sesiones, memoria, habilidades, `CLAUDE.md`, configuración y servidores MCP. Desmárcala o ejecuta `share Work` para volver a compartir. [Detalles](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)

### ¿Pueden comunicarse entre sí las sesiones de Claude Code de diferentes cuentas de Claude?

Sí, mientras ambas cuentas compartan Claude Code. El nombre de una sesión es su dirección: copia el nombre de una sesión en una cuenta (desde la barra de menú o `claude-multi-desktop peers`) y pide a una sesión en otra cuenta que le envíe un mensaje o asuma su trabajo. Utiliza las herramientas `ListAgents` y `SendMessage` de Claude Code, y las respuestas vuelven automáticamente. Consulta [Sesiones que se comunican entre cuentas](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#sessions-talk-across-accounts).

### ¿Necesito Terminal?

En un Mac, no. La aplicación de barra de menú (en el instalador para Mac y la imagen de disco, consulta [Install](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)) añade una cuenta con un nombre y un estilo de icono, y abre su ventana; su ventana de configuración la renombra, cambia su icono y color, o la elimina. La línea de comandos hace lo mismo y, además, te permite automatizarlo. En Windows y Linux añades una cuenta con un comando y luego la abres desde el menú.

### ¿Por qué una ventana abierta muestra el icono normal de Claude?

El icono personalizado pertenece al lanzador. Una vez que una ventana está abierta, su icono y nombre en el Dock o la barra de tareas provienen de Claude, y esta herramienta nunca modifica Claude. Inicia las cuentas desde los lanzadores, que tienen sus propios iconos.

### Un lanzador dejó de abrirse. ¿Qué pasó?

Un lanzador recuerda dónde estaba Claude.app cuando lo creaste. Si mueves Claude.app o lo reinstalas en otro lugar, `list` muestra el lanzador como `broken` y `claude-multi-desktop doctor --fix` lo redirige al nuevo lugar. Los inicios de sesión y los chats no se modifican.

### ¿Esto modifica, copia o vuelve a firmar Claude?

No. Los lanzadores solo abren el Claude que ya tienes, con un flag público de Electron. Las actualizaciones propias de Claude siguen funcionando para todas las cuentas.

### ¿Cómo elimino una cuenta o desinstalo el programa?

En la aplicación de barra de menú, abre Settings → Accounts, selecciona la cuenta y elige **Remove Account…**; marca *Also delete its sign-in and chats on this Mac* para eliminar una cuenta en la que hayas iniciado sesión por error. En la Terminal, `claude-multi-desktop remove Work` elimina el lanzador, y `remove Work --delete-data` elimina también la carpeta de esa cuenta. Para desinstalar la herramienta, elimina tus lanzadores y luego elimina el comando según cómo lo hayas instalado (por ejemplo `brew uninstall claude-multi-desktop`; los pasos para el instalador de Mac están en [Install](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)). Tu primera cuenta nunca se ve afectada.

### ¿Es una herramienta oficial de Anthropic?

No. Es un proyecto de código abierto independiente y no está afiliado ni avalado por Anthropic. "Claude" es una marca comercial de Anthropic. Cada cuenta en la que inicies sesión sigue sujeta a los términos de Anthropic; consulta el [aviso legal](#aviso-legal).

</details>

## Aviso legal

claude-multi-desktop es un proyecto de código abierto independiente. No está afiliado a, avalado ni respaldado por Anthropic. "Claude" y "Claude Desktop" son marcas registradas de Anthropic.

**Uso previsto.** La herramienta está diseñada para una persona que mantiene abiertas una cuenta personal y otra de trabajo de Claude al mismo tiempo, como se describe en [Para quién es](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for). Cualquier otro uso, como ejecutar otros tipos de perfiles, está fuera de su uso previsto y es bajo tu propia responsabilidad.

**Uso aceptable.** Usa esta herramienta solo para fines legítimos y únicamente con cuentas de Claude a las que tengas derecho a acceder. No la uses:

- para abusar de las cuotas de uso, es decir, para eludir, explotar, agrupar o ampliar los límites de uso, los límites de velocidad o las restricciones del plan, por ejemplo cambiando a otra cuenta para seguir trabajando después de que una haya alcanzado su límite. Este proyecto no admite este uso;
- para compartir cuentas o inicios de sesión con otras personas, o para usar cuentas que no sean tuyas;
- para cualquier cosa que no permita la Política de uso, los Términos para consumidores o los Términos comerciales de Anthropic, o las normas de tu empleador.

Eres responsable de cómo uses tus cuentas. Anthropic puede restringir o cerrar cuentas que incumplan sus términos, y los autores de este proyecto no asumen ninguna responsabilidad por ello ni por ninguna otra consecuencia de su uso. El software se proporciona "tal cual", sin garantía de ningún tipo (consulta [LICENSE](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)).

## Desarrollo

`bash tests/test.sh` ejecuta las pruebas en una carpeta temporal de inicio con una versión de prueba de Claude.app. Estas crean, listan, reparan y eliminan lanzadores, verifican el icono y el archivo plist, cierran procesos de la versión de prueba de Claude y asignan sesiones falsas a cuentas, sin abrir nunca Claude. `tests/test_linux.sh` y `tests/test_windows.ps1` hacen lo mismo en Linux y Windows. CI ejecuta los tres, junto con ShellCheck. `tests/real_linux.sh` y `tests/real_windows.ps1` se ejecutan en CI con el Claude Desktop real, sin iniciar sesión. El demo de arriba se extrae de [`demo/demo.html`](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/demo/demo.html) y se reconstruye con `python3 demo/render.py`.

[Registro de cambios](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md) · [Licencia MIT](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)
