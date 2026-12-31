# claude-multi-desktop

<!-- languages -->
[English](https://github.com/jackson-cmd/claude-multi-desktop#readme) | [简体中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-CN.md) | [繁體中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-TW.md) | [日本語](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ja.md) | [한국어](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ko.md) | [Español](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.es.md) | [Français](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.fr.md) | [Deutsch](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.de.md) | **Português**
<!-- /languages -->

Esta página é uma tradução. O [README em inglês](https://github.com/jackson-cmd/claude-multi-desktop#readme) é a referência.

**Execute várias contas do Claude Desktop ao mesmo tempo, no macOS, Windows e Linux.** Cada janela mantém sua própria entrada. Para o Claude Code, você escolhe por conta. Contas compartilhadas usam uma configuração do Claude Code, e suas sessões podem se comunicar. Uma conta separada tem suas próprias sessões, memória, habilidades e `CLAUDE.md`. No Mac, um item gratuito na barra de menus também exibe o uso de cada conta ao vivo e atualiza o Claude para todas elas com um clique.

<p>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-macos.pt-br.svg" alt="Baixar para macOS" height="32"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop-setup.cmd"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-windows.pt-br.svg" alt="Baixar para Windows" height="32"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.deb"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-linux.pt-br.svg" alt="Baixar para Linux" height="32"></a>
</p>

- **macOS:** abra a imagem de disco (.dmg), arraste **Claude Multi Desktop Bar** para Aplicativos e abra o app. Sua janela de Configurações adiciona suas contas.
- **Windows:** clique duas vezes no arquivo e digite um nome para a nova conta, como Work. **Claude Work** abre com sua própria tela de login.
- **Linux** (Ubuntu e Debian): abra o `.deb` para instalá-lo e execute `claude-multi-desktop add Work`.

Você precisa do [Claude Desktop](https://claude.ai/download). O macOS pergunta uma vez antes de abrir o app: [o que clicar](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#if-macos-blocks-the-app-or-installer). Se o Windows exibir *Windows protected your PC*, clique em **More info** e depois em **Run anyway**.

Um script para cada sistema, sem nada mais para instalar. Ele nunca modifica o Claude.

> **Não oficial, apenas para uso legítimo.** Ele foi criado para uma pessoa com uma conta pessoal e uma conta de trabalho do Claude (veja [para quem é](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for)). Não o use para contornar limites de uso ou compartilhar contas; usar várias contas para abusar das cotas de uso não é suportado. Veja o [aviso legal](#aviso-legal).

[**Manual: como usar**](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) · [Site](https://jackson-cmd.github.io/claude-multi-desktop/pt-br/) · [Guia completo](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md) · [O que foi testado](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-has-been-tested) · [Outras ferramentas](#outras-ferramentas) · [FAQ](#perguntas-frequentes) · [Registro de alterações](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md)

[![tests](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml/badge.svg)](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)

<p align="center"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/demo.gif" alt="Uma demonstração de 75 segundos: claude-multi-desktop add Work cria um iniciador; as contas Work e Personal abrem em duas janelas, cada uma com seu próprio entrar, compartilhando um ~/.claude; o nome de uma sessão do Claude Code na conta Work é copiado da barra de menus e colado em uma sessão na conta Personal, que pergunta onde ela parou e assume o trabalho; uma caixa de seleção em Settings (Configurações) então mantém a conta Work separada, e a pasta compartilhada torna-se duas, ~/.claude-work para Work e ~/.claude para as outras; o item da barra de menus mostra o uso de cada conta e oferece uma atualização do Claude com um clique; um limite de uso rigoroso é definido para a conta Work em Settings, e quando ele é atingido, uma janela avisa e suas sessões do Claude Code pausam, até serem retomadas pelo menu, aberto com um atalho de teclado. As contas e valores são exemplos." width="860"></p>

## Início rápido

Os botões de download no topo são o caminho mais rápido. Para instalar o comando em um terminal:

**macOS**

```bash
brew install jackson-cmd/tap/claude-multi-desktop
```

**Windows 10 e 11**, no PowerShell; abra um novo terminal em seguida:

```powershell
irm https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.ps1 -OutFile "$env:TEMP\claude-multi-desktop.ps1"
powershell -ExecutionPolicy Bypass -File "$env:TEMP\claude-multi-desktop.ps1" install
```

**Linux**; faça logout e login novamente se o comando não for encontrado em seguida:

```bash
mkdir -p ~/.local/bin
curl -fsSL https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop -o ~/.local/bin/claude-multi-desktop
chmod +x ~/.local/bin/claude-multi-desktop
```

Então, em todos os sistemas:

```bash
claude-multi-desktop add Work            # a launcher called "Claude Work" with its own sign-in
claude-multi-desktop open Work           # opens a second Claude window; log in with your other account's email
claude-multi-desktop add Main --default  # a launcher for the account you already use
```

Agora você tem o **Claude Work** e o **Claude Main** junto com seus outros apps: no Spotlight e Launchpad no Mac, no menu Iniciar no Windows, no menu de aplicativos no Linux. Clique na conta que desejar; ambas permanecem abertas lado a lado. Enquanto outra conta estiver aberta, o ícone normal do Claude apenas traz aquela janela para a frente, portanto use o **Claude Main** para abrir sua primeira conta. Cada conta faz o entrar uma única vez, em sua própria janela, e permanece conectada depois disso. Faça o login com seu endereço de e-mail, não com Continue with Google. O Claude envia um link por e-mail: abra-o no seu celular e digite o código que a página mostra na janela da conta. Se clicado neste computador, o link ou o entrar com Google pode abrir na janela de outra conta.

Novato? No Mac, o [manual](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) vai da instalação até a segunda conta e o uso diário, passo a passo, com imagens. O que é diferente nos outros sistemas está em [Windows e Linux](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux).

Prefere clicar em vez de digitar? No Mac, `claude-multi-desktop bar --install` adiciona o [app da barra de menus](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar), cuja janela de Configurações adiciona, renomeia, altera o estilo e remove contas. Sem Homebrew? [Baixe a imagem de disco (.dmg)](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg) e arraste o app para Aplicativos, ou veja [Instalar](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) para as outras formas: um instalador (.pkg) para Mac (ele também adiciona o comando), PyPI e um plugin do Claude Code.

## Por que é diferente

Aqui, as entradas são sempre separadas, e uma caixa de seleção por conta decide se o Claude Code dela é compartilhado ou separado.

- **Compartilhada: uma configuração do Claude Code para todas as contas.** Esta é a opção padrão. Habilidades, `CLAUDE.md`, memória e servidores MCP configurados em uma conta funcionam em todas, porque todas as contas leem o mesmo `~/.claude`. [O que é compartilhado →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-is-shared-and-what-is-not)
- **Separada: um Claude Code próprio.** Marque a caixa e a conta terá suas próprias sessões, memória, habilidades, `CLAUDE.md`, configurações e servidores MCP, então, a partir daí, seu trabalho permanece apenas nessa conta. Suas sessões anteriores são mantidas, e você pode voltar atrás a qualquer momento. [Como →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **Sessões se comunicam entre contas compartilhadas.** O nome de uma sessão é seu endereço: copie o nome de uma sessão do Claude Code em uma conta, passe para uma sessão em outra conta, e essa sessão trocará mensagens com a primeira usando as ferramentas integradas `ListAgents` e `SendMessage` do Claude Code, por exemplo, para assumir seu trabalho. [Como →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address)
- **Um app da barra de menus gratuito no macOS.** Uso de 5 horas e semanal de cada conta, ao vivo, com horários de reinício; troca entre contas; um clique para instalar uma atualização do Claude baixada em todas as contas; e uma janela de Configurações para renomear, restilizar, reordenar ou remover contas. Sem chave de licença, período de teste ou conta. [Barra de menus →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar)
- **O Claude permanece como é distribuído.** Cada iniciador abre o Claude que você já tem com a flag pública `--user-data-dir` do Electron: não faz cópia do Claude, não reassina nada e não executa nada em segundo plano, e as atualizações do próprio Claude chegam a todas as contas. [Como funciona →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#how-it-works)

## O que você pode fazer

O app da barra de menus e suas Configurações são para macOS. Os comandos funcionam em todos os sistemas, exceto `update` e `bar`.

| Você quer | Comece com | Guia |
|---|---|---|
| Abrir outra conta em sua própria janela | `claude-multi-desktop add Work` | [comandos](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| Ver o uso de cada conta e alternar contas pela barra de menus | Claude Multi Desktop Bar | [barra de menus](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| Passar o trabalho para uma sessão do Claude Code em outra conta | copie o nome dela (barra de menus ou `claude-multi-desktop peers`), então peça ao Claude Code | [sessões entre contas](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address) |
| Escolher se uma conta compartilha a configuração do Claude Code com as outras ou mantém a sua própria | Settings → Accounts → Claude Code, ou `claude-multi-desktop separate Work` / `share Work` | [contas separadas](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate) |
| Instalar uma atualização do Claude enquanto várias contas estão abertas | `claude-multi-desktop update` | [atualizando o Claude](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#updating-claude-desktop) |
| Receber um aviso antes que uma conta se esgote, ou pausar suas sessões do Claude Code em um limite definido por você | Settings → Accounts → Usage limits | [limites de uso](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#usage-limits) |
| Abrir o menu da barra de menus a partir de qualquer app | Settings → General → Shortcut | [barra de menus](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| Ver quais contas estão abertas e seu uso registrado | `claude-multi-desktop status` | [comandos](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| Dar a cada iniciador seu próprio ícone e nome, ou alterá-los depois | Settings → Accounts, ou `claude-multi-desktop add Work --icon claude` | [ícones e nomes](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#icons-and-names) |
| Fazer tudo isso sem o Terminal | o app da barra de menus (instalador, imagem de disco ou `bar --install`) | [instalar](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) |
| Reparar um iniciador após o Claude.app ter sido movido | `claude-multi-desktop doctor --fix` | [comandos](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| Remover uma conta, ou uma em que você entrou por engano | Settings → Accounts → Remove Account…, ou `claude-multi-desktop remove Work --delete-data` | [comandos](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |

## Novidades

- **0.2.0** · **Windows e Linux**: os mesmos comandos, com cada conta no menu Iniciar ou no menu de aplicativos. [Windows e Linux →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux)
- **0.1.8** · **Compartilhada ou separada, sua escolha para cada conta**: uma caixa de seleção em Settings → Accounts (Configurações → Contas) dá à conta suas próprias sessões, memória, habilidades, `CLAUDE.md` e servidores MCP, começando a partir de uma cópia da sua. Desmarque para compartilhar novamente. [Contas separadas →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **0.1.7** · **Veja quando o Claude Code precisa de um novo entrar**: o app da barra de menus fica vermelho quando claude.ai para de fornecer o token do Claude Code de uma conta, indica se você deve entrar novamente ou aprovar o Claude e abre uma nova sessão do Code assim que você entrar. Uma conta que o Claude fechou para uma atualização abre novamente. [Entradas →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#when-claude-code-asks-you-to-sign-in-again)

Cada versão está no [changelog](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md).

## Outras ferramentas

Várias ferramentas gratuitas executam mais de uma conta do Claude Desktop. Elas oferecem opções diferentes, e a mais adequada depende do que você quer compartilhar.

| Tool | Approach | Pick it when | Downside |
|---|---|---|---|
| **claude-multi-desktop** (este) | Um script para macOS, Windows e Linux, e um item gratuito na barra de menus no macOS; logins separados; cada conta compartilha um `~/.claude` ou tem o seu próprio | você quer escolher por conta entre uma configuração do Claude Code compartilhada, com sessões que se comunicam entre as contas, e uma separada, e no Mac ter uso ao vivo mais atualizações com um clique na barra de menus sem custo | Uma janela aberta exibe o ícone normal do Claude; no Mac, atualizar o Claude fecha todas as contas por um momento (elas reabrem sozinhas); o uso ao vivo lê o login salvo de cada conta, então o macOS pede uma vez o acesso ao chaveiro |
| [claude-multiprofile](https://github.com/jmdarre-v/claude-multiprofile) | Ferramenta npm; perfis separados do Desktop e do Claude Code, comando `doctor` | você quer que cada conta seja isolada desde o início, inclusive o Claude Code | Requer Node.js; uma skill adicionada a um perfil precisa ser copiada ou vinculada aos outros |
| [claude-fix](https://github.com/sarhej/claude-fix) | Script shell com iniciadores isolados e um roteador opcional de login | você quer iniciadores isolados instalados pelo Homebrew | Uma janela aberta exibe o ícone normal do Claude no Dock; links de login podem chegar à janela errada se o roteador não estiver ativo |
| [Duplex](https://github.com/bnimit/duplex) | App SwiftUI para qualquer app Electron | você quer uma interface gráfica e outras apps Electron também | Apenas a primeira cópia é gratuita, mais cópias exigem uma licença de US$ 9; cada cópia é reassinada no seu Mac e mantém seu login sob uma chave fixa em vez do chaveiro do macOS |
| [claude-desktop-twins](https://github.com/dakiquang/claude-desktop-twins) | CLI Bash via Homebrew que cria uma cópia reassinada do Claude.app por conta com seu próprio bundle id; um app pago na barra de menus (Premium) por cima | você quer que cada conta seja seu próprio app Mac com seu próprio ícone no Dock, entrada no Cmd-Tab e notificações | As cópias não se atualizam sozinhas no CLI gratuito, então você precisa reconstruir cada uma após uma atualização do Claude; passkeys não funcionam nas cópias; a barra de menus, o uso por conta e as atualizações com um botão estão no Premium (US$ 9.99), cujo uso de atualização passa pelo Claude Code e consome um pouco do limite |
| [claude-desktop-clone](https://github.com/vodongha/claude-desktop-clone) | PowerShell, para Windows; perfis compartilham o Claude Code por padrão | você usa apenas Windows | Cowork é executado em apenas um perfil por vez |

## Perguntas frequentes

<details>
<summary>Duas contas ao mesmo tempo, habilidades compartilhadas e <code>CLAUDE.md</code>, sessões entre contas, Terminal, ícone no Dock, iniciadores quebrados, desinstalação e se isso é oficial</summary>

### Como usar duas contas do Claude ao mesmo tempo?

Execute `claude-multi-desktop add Work`, abra o **Claude Work** e entre com o endereço de e-mail da segunda conta. Abra o link enviado por e-mail no seu celular e digite o código exibido na janela do Claude Work. Sua primeira conta continua funcionando na própria janela, e ambas permanecem abertas lado a lado.

### Como executar duas contas do Claude Desktop no Windows?

Execute os [comandos de instalação](#início-rápido) no PowerShell, abra um novo terminal e execute `claude-multi-desktop add Work`. O Claude Work então estará no menu Iniciar e abrirá em sua própria janela com seu próprio login. Funciona no Windows 10 e 11. O app da barra de menus, o uso em tempo real e as atualizações com um clique são apenas para macOS. [Passo a passo](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-windows.html)

### Como executar duas contas do Claude Desktop no Linux?

Execute os [comandos de instalação](#início-rápido) em um terminal, depois `claude-multi-desktop add Work`. O Claude Work então aparece no menu de aplicativos e abre em sua própria janela com seu próprio login. Ele foi testado no Ubuntu 22.04 e 24.04 com o Claude Desktop do pacote da Anthropic. O app da barra de menus, o uso em tempo real e as atualizações com um clique são apenas para macOS. [Passo a passo](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-linux.html)

### Por que abrir o Claude uma segunda vez apenas traz a mesma janela de volta?

Claude Desktop permite apenas uma cópia em execução por pasta de dados. Um iniciador desta ferramenta inicia o Claude com uma pasta de dados diferente, então uma segunda janela independente é aberta.

### Minhas habilidades do Claude Code, `CLAUDE.md` e servidores MCP funcionam em todas as contas?

Sim. Todas as contas leem o mesmo `~/.claude`, então eles estão disponíveis em todas as contas, e uma alteração feita em uma conta aparece nas outras na próxima vez que uma sessão é iniciada. A exceção é uma conta que você [mantém separada](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate).

### Posso manter as sessões e a memória do Claude Code de duas contas separadas?

Sim. Em Configurações → Accounts, marque **Keep sessions and setup separate from my other accounts** ou execute `claude-multi-desktop separate Work`. A conta passará a ter suas próprias sessões, memória, habilidades, `CLAUDE.md`, configurações e servidores MCP. Desmarque ou execute `share Work` para compartilhar novamente. [Detalhes](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)

### As sessões do Claude Code em contas diferentes do Claude podem se comunicar?

Sim, desde que ambas as contas compartilhem o Claude Code. O nome de uma sessão é o seu endereço: copie o nome de uma sessão em uma conta (no menu bar ou com `claude-multi-desktop peers`) e peça a uma sessão em outra conta para enviar uma mensagem ou assumir o trabalho. Ele usa as ferramentas `ListAgents` e `SendMessage` do Claude Code, e as respostas voltam automaticamente. Veja [Sessões se comunicam entre contas](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#sessions-talk-across-accounts).

### Preciso do Terminal?

No Mac, não. O app da barra de menus (no instalador e na imagem de disco do Mac, veja [Instalar](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)) adiciona uma conta com um nome e um estilo de ícone e abre sua janela; a janela de Configurações renomeia a conta, altera seu ícone e cor ou a remove. A linha de comando faz o mesmo e também permite criar scripts. No Windows e no Linux, você adiciona uma conta com um comando e depois a abre pelo menu.

### Por que uma janela aberta exibe o ícone normal do Claude?

O ícone personalizado pertence ao iniciador. Assim que uma janela é aberta, seu ícone e nome no Dock ou na barra de tarefas vêm do Claude, e esta ferramenta nunca modifica o Claude. Inicie as contas a partir dos iniciadores, que têm seus próprios ícones.

### Um iniciador parou de abrir. O que aconteceu?

Um iniciador lembra onde estava o Claude.app quando você o criou. Se você mover o Claude.app ou reinstalá-lo em outro lugar, `list` exibe o iniciador como `broken` e `claude-multi-desktop doctor --fix` aponta para o novo local. As entradas e conversas não são alteradas.

### Isso modifica, copia ou reassina o Claude?

Não. Os iniciadores apenas abrem o Claude que você já tem, com uma flag pública do Electron. As atualizações do próprio Claude continuam funcionando para todas as contas.

### Como remover uma conta ou desinstalar?

No app da barra de menus, abra Configurações → Accounts, selecione a conta e escolha **Remove Account…**; marque *Also delete its sign-in and chats on this Mac* para remover uma conta na qual você entrou por engano. No Terminal, `claude-multi-desktop remove Work` exclui o iniciador, e `remove Work --delete-data` exclui também a pasta dessa conta. Para desinstalar a ferramenta, remova seus iniciadores e, em seguida, remova o comando da mesma forma que o instalou (por exemplo, `brew uninstall claude-multi-desktop`; as etapas para o instalador do Mac estão em [Instalar](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)). Sua primeira conta nunca é alterada.

### Isso é uma ferramenta oficial da Anthropic?

Não. É um projeto open-source independente e não está afiliado ou endossado pela Anthropic. "Claude" é uma marca registrada da Anthropic. Cada conta em que você entrar continua sujeita aos termos da Anthropic; veja o [aviso de isenção de responsabilidade](#aviso-legal).

</details>

## Aviso legal

claude-multi-desktop é um projeto open-source independente. Não é afiliado, endossado ou apoiado pela Anthropic. "Claude" e "Claude Desktop" são marcas registradas da Anthropic.

**Uso pretendido.** A ferramenta foi criada para uma pessoa que mantém uma conta pessoal e uma conta de trabalho do Claude abertas lado a lado, conforme descrito em [Para quem é](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for). Qualquer outro uso, como executar outros tipos de perfis, está fora do uso pretendido e é por sua conta e risco.

**Uso aceitável.** Use esta ferramenta apenas para fins legítimos e apenas com contas Claude que você tem direito de usar. Não a use:

- para burlar cotas de uso, ou seja, contornar, explorar, agrupar ou esticar limites de uso, limites de taxa ou restrições de plano, por exemplo, trocando para outra conta para continuar trabalhando após uma ter atingido seu limite. Este projeto não apoia esse tipo de uso;
- para compartilhar contas ou acessos com outras pessoas ou para usar contas que não são suas;
- para qualquer coisa que os Termos de Uso para Consumidores, Termos Comerciais ou Política de Uso da Anthropic, ou as regras da sua empresa, não permitam.

Você é responsável por como usa suas contas. A Anthropic pode restringir ou fechar contas que violarem seus termos, e os autores deste projeto não assumem nenhuma responsabilidade por isso ou por qualquer outra consequência de seu uso. O software é fornecido "no estado em que se encontra", sem garantia de qualquer tipo (veja [LICENSE](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)).

## Desenvolvimento

`bash tests/test.sh` executa os testes em uma pasta home temporária com um Claude.app de substituição. Eles criam, listam, reparam e removem iniciadores, verificam o ícone e o plist, fecham os processos do Claude de substituição e mapeiam sessões falsas para contas, sem nunca abrir o Claude. `tests/test_linux.sh` e `tests/test_windows.ps1` fazem o mesmo no Linux e no Windows. O CI executa os três, junto com o ShellCheck. `tests/real_linux.sh` e `tests/real_windows.ps1` são executados no CI com o Claude Desktop real, sem fazer login. A demonstração no topo é extraída de [`demo/demo.html`](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/demo/demo.html) e reconstruída com `python3 demo/render.py`.

[Registro de alterações](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md) · [Licença MIT](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)
