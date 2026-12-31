# claude-multi-desktop

<!-- languages -->
[English](https://github.com/jackson-cmd/claude-multi-desktop#readme) | [简体中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-CN.md) | [繁體中文](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.zh-TW.md) | [日本語](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ja.md) | [한국어](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.ko.md) | [Español](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.es.md) | **Français** | [Deutsch](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.de.md) | [Português](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/readme/README.pt-BR.md)
<!-- /languages -->

Cette page est une traduction. Le [README en anglais](https://github.com/jackson-cmd/claude-multi-desktop#readme) fait foi.

**Exécutez plusieurs comptes Claude Desktop en même temps, sur macOS, Windows et Linux.** Chaque fenêtre conserve sa propre connexion. Pour Claude Code, vous choisissez par compte. Les comptes partagés utilisent une seule configuration, et leurs sessions peuvent communiquer entre elles. Un compte indépendant possède ses propres sessions, mémoire, compétences et `CLAUDE.md`. Sur Mac, un élément gratuit de la barre de menu affiche également en direct l’utilisation de chaque compte et met à jour Claude pour tous en un clic.

<p>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-macos.fr.svg" alt="Télécharger pour macOS" height="32"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop-setup.cmd"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-windows.fr.svg" alt="Télécharger pour Windows" height="32"></a>
<a href="https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.deb"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/download-linux.fr.svg" alt="Télécharger pour Linux" height="32"></a>
</p>

- **macOS** : ouvrez l’image disque, glissez **Claude Multi Desktop Bar** dans Applications et ouvrez-le. Sa fenêtre des paramètres ajoute vos comptes.
- **Windows** : double-cliquez sur le fichier et saisissez un nom pour le nouveau compte, par exemple Work. **Claude Work** s’ouvre avec sa propre connexion.
- **Linux** (Ubuntu et Debian) : ouvrez le `.deb` pour l’installer, puis exécutez `claude-multi-desktop add Work`.

Vous avez besoin de [Claude Desktop](https://claude.ai/download). macOS demande une fois avant d’ouvrir l’application : [où cliquer](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#if-macos-blocks-the-app-or-installer). Si Windows affiche *Windows protected your PC*, cliquez sur **More info**, puis sur **Run anyway**.

Un script par système, sans rien d’autre à installer. Il ne modifie jamais Claude.

> **Non officiel, réservé à un usage légitime.** Il est conçu pour une personne disposant d’un compte Claude personnel et d’un compte professionnel (voir [à qui il s’adresse](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for)). Ne l’utilisez pas pour contourner les limites d’utilisation ou partager des comptes ; l’utilisation de plusieurs comptes pour abuser des quotas n’est pas prise en charge. Voir le [déni de responsabilité](#avertissement).

[**Manuel : comment l’utiliser**](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) · [Site web](https://jackson-cmd.github.io/claude-multi-desktop/fr/) · [Guide complet](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md) · [Ce qui a été testé](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-has-been-tested) · [Autres outils](#autres-outils) · [FAQ](#faq) · [Journal des modifications](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md)

[![tests](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml/badge.svg)](https://github.com/jackson-cmd/claude-multi-desktop/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)

<p align="center"><img src="https://jackson-cmd.github.io/claude-multi-desktop/assets/demo.gif" alt="Une démo de 75 secondes : claude-multi-desktop add Work crée un lanceur ; les comptes Work et Personal s&#x27;ouvrent dans deux fenêtres, chacun avec sa propre connexion, partageant un seul ~/.claude ; le nom d&#x27;une session de Claude Code du compte Work est copié depuis la barre de menu et collé dans une session du compte Personal, qui demande où elle s&#x27;était arrêtée et reprend son travail ; une case à cocher dans Settings (Paramètres) rend ensuite le compte Work indépendant, et le dossier partagé devient deux dossiers, ~/.claude-work pour Work et ~/.claude pour les autres ; l&#x27;élément de la barre de menu affiche l&#x27;utilisation de chaque compte et propose une mise à jour de Claude en un clic ; une limite d&#x27;utilisation stricte est définie pour le compte Work dans Settings, et lorsqu&#x27;elle est atteinte, une fenêtre le signale et ses sessions de Claude Code se mettent en pause, jusqu&#x27;à ce qu&#x27;elles soient reprises depuis le menu, ouvert avec un raccourci clavier. Les comptes et les chiffres sont des exemples." width="860"></p>

## Démarrage rapide

Les boutons de téléchargement en haut sont la méthode la plus rapide. Pour installer la commande dans un terminal à la place :

**macOS**

```bash
brew install jackson-cmd/tap/claude-multi-desktop
```

**Windows 10 et 11**, dans PowerShell ; ouvrez un nouveau terminal ensuite :

```powershell
irm https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.ps1 -OutFile "$env:TEMP\claude-multi-desktop.ps1"
powershell -ExecutionPolicy Bypass -File "$env:TEMP\claude-multi-desktop.ps1" install
```

**Linux** ; déconnectez-vous puis reconnectez-vous si la commande n’est pas trouvée ensuite :

```bash
mkdir -p ~/.local/bin
curl -fsSL https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop -o ~/.local/bin/claude-multi-desktop
chmod +x ~/.local/bin/claude-multi-desktop
```

Ensuite, sur tous les systèmes :

```bash
claude-multi-desktop add Work            # a launcher called "Claude Work" with its own sign-in
claude-multi-desktop open Work           # opens a second Claude window; log in with your other account's email
claude-multi-desktop add Main --default  # a launcher for the account you already use
```

Vous avez maintenant **Claude Work** et **Claude Main** avec vos autres applications : dans Spotlight et Launchpad sur Mac, dans le menu Démarrer (Start menu) sur Windows, dans le menu des applications sur Linux. Cliquez sur le compte souhaité ; les deux restent ouverts côte à côte. Lorsqu’un autre compte est ouvert, l’icône normale de Claude ne fait que ramener cette fenêtre au premier plan. Utilisez donc **Claude Main** pour ouvrir votre premier compte. Chaque compte se connecte une fois, dans sa propre fenêtre, et reste connecté par la suite. Connectez-vous avec votre adresse e-mail, et non avec *Continuer avec Google*. Claude envoie un lien par e-mail : ouvrez-le sur votre téléphone et saisissez le code affiché sur cette page dans la fenêtre du compte. Si vous cliquez sur ce lien ou sur la connexion Google depuis cet ordinateur, il peut s’ouvrir dans la fenêtre d’un autre compte.

Nouveau utilisateur ? Sur Mac, le [manuel](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/manual.md) couvre l’installation jusqu’à l’ajout d’un deuxième compte et l’utilisation quotidienne, étape par étape, avec des captures d’écran. Les différences pour les autres systèmes sont détaillées dans [Windows et Linux](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux).

Préférez cliquer plutôt que taper ? Sur un Mac, `claude-multi-desktop bar --install` ajoute l’[application de la barre de menu](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar), dont la fenêtre des paramètres permet d’ajouter, renommer, restyler et supprimer des comptes. Pas de Homebrew ? [Télécharger l’image disque](https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.dmg) et glissez l’application dans Applications, ou consultez [Installation](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) pour les autres méthodes : un programme d’installation (.pkg) pour Mac (il ajoute aussi la commande), PyPI et un plugin Claude Code.

## Pourquoi c'est différent

La plupart des autres outils font ce choix à votre place. Ici, les connexions sont toujours indépendantes, et une case à cocher par compte détermine si sa configuration de Claude Code est partagée ou indépendante.

- **Partagé : une seule configuration de Claude Code pour tous les comptes.** Il s’agit du paramètre par défaut. Les compétences, `CLAUDE.md`, la mémoire et les serveurs MCP configurés dans un compte fonctionnent dans tous les autres, car chaque compte lit le même `~/.claude`. [Ce qui est partagé →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#what-is-shared-and-what-is-not)
- **Indépendant : un Claude Code propre à chaque compte.** Cochez la case et le compte obtient ses propres sessions, mémoire, compétences, `CLAUDE.md`, paramètres et serveurs MCP, de sorte que son travail reste isolé dans ce compte. Ses anciennes sessions sont conservées, et vous pouvez revenir en arrière à tout moment. [Comment faire →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **Les sessions communiquent entre les comptes partagés.** Le nom d’une session est son adresse : copiez le nom d’une session Claude Code dans un compte, donnez-le à une session dans un autre compte, et cette session peut lui envoyer des messages avec les outils intégrés `ListAgents` et `SendMessage` de Claude Code, par exemple pour reprendre son travail. [Comment faire →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address)
- **Une application de la barre de menu gratuite sur macOS.** Utilisation en temps réel (5 heures et hebdomadaire) avec les heures de réinitialisation pour chaque compte ; changement de compte ; installation en un clic des mises à jour de Claude téléchargées pour tous les comptes ; et une fenêtre des paramètres pour renommer, restyler, réorganiser ou supprimer des comptes. Aucune clé de licence, essai ou compte requis. [Barre de menu →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar)
- **Claude reste tel quel.** Chaque lanceur ouvre le Claude que vous avez déjà avec le flag public `--user-data-dir` d’Electron : il ne duplique pas Claude, ne re-signe rien et n’exécute rien en arrière-plan, et les mises à jour de Claude atteignent tous les comptes. [Fonctionnement →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#how-it-works)

## Ce que vous pouvez faire

L’application de la barre de menu et ses paramètres ne concernent que macOS. Les commandes fonctionnent sur tous les systèmes, sauf `update` et `bar`.

| Vous voulez | Commencer par | Guide |
|---|---|---|
| Ouvrir un autre compte dans sa propre fenêtre | `claude-multi-desktop add Work` | [commandes](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| Voir l’utilisation de chaque compte et changer de compte depuis la barre de menu | Claude Multi Desktop Bar | [barre de menu](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| Confier du travail à une session Claude Code dans un autre compte | copier son nom (barre de menu ou `claude-multi-desktop peers`), puis demander à Claude Code | [sessions entre comptes](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#a-sessions-name-is-its-address) |
| Choisir si un compte partage Claude Code avec les autres ou garde sa propre configuration | Settings → Accounts → Claude Code, ou `claude-multi-desktop separate Work` / `share Work` | [comptes indépendants](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate) |
| Installer une mise à jour de Claude alors que plusieurs comptes sont ouverts | `claude-multi-desktop update` | [mise à jour de Claude](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#updating-claude-desktop) |
| Recevoir un avertissement avant qu’un compte n’atteigne sa limite, ou mettre en pause ses sessions Claude Code à une limite définie | Settings → Accounts → Usage limits | [limites d’utilisation](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#usage-limits) |
| Ouvrir le menu de la barre de menu depuis n’importe quelle application | Settings → General → Shortcut | [barre de menu](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#menu-bar) |
| Voir quels comptes sont ouverts et leur utilisation enregistrée | `claude-multi-desktop status` | [commandes](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| Donner à chaque lanceur sa propre icône et son nom, ou les modifier plus tard | Settings → Accounts, ou `claude-multi-desktop add Work --icon claude` | [icônes et noms](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#icons-and-names) |
| Tout faire sans le Terminal | l’application de la barre de menu (programme d’installation (.pkg), image disque (.dmg) ou `bar --install`) | [installation](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install) |
| Réparer un lanceur après le déplacement de Claude.app | `claude-multi-desktop doctor --fix` | [commandes](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |
| Supprimer un compte, ou un compte connecté par erreur | Settings → Accounts → Remove Account…, ou `claude-multi-desktop remove Work --delete-data` | [commandes](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#commands) |

## Nouveautés

- **0.2.0** · **Windows et Linux** : les mêmes commandes, chaque compte dans le menu Démarrer ou le menu des applications. [Windows et Linux →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#windows-and-linux)
- **0.1.8** · **Partagé ou indépendant, votre choix pour chaque compte** : une case à cocher dans la fenêtre des paramètres → Accounts (Comptes) donne à un compte sa propre configuration de Claude Code (sessions, mémoire, compétences, `CLAUDE.md` et serveurs MCP), en partant d’une copie de la vôtre. Décochez-la pour partager à nouveau. [Comptes indépendants →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)
- **0.1.7** · **Savoir quand Claude Code a besoin d’une nouvelle connexion** : l’application de la barre de menu devient rouge quand claude.ai cesse de fournir le jeton de Claude Code à un compte, indique s’il faut se reconnecter ou approuver Claude, et ouvre une nouvelle session Code une fois la connexion établie. Un compte fermé par Claude pour une mise à jour s’ouvre à nouveau. [Connexions →](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#when-claude-code-asks-you-to-sign-in-again)

Chaque version est répertoriée dans le [journal des modifications](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md).

## Autres outils

Plusieurs outils gratuits permettent d’exécuter plusieurs comptes Claude Desktop. Ils adoptent des approches différentes, et le choix dépend de ce que vous souhaitez partager.

| Tool | Approche | À choisir si | Inconvénient |
|---|---|---|---|
| **claude-multi-desktop** (celui-ci) | Un script pour macOS, Windows et Linux, et une application gratuite de la barre de menu sur macOS ; connexions indépendantes ; chaque compte partage un seul `~/.claude` ou a le sien | vous souhaitez choisir par compte entre une configuration de Claude Code partagée, avec des sessions qui communiquent entre les comptes, et une configuration indépendante, et sur Mac, une utilisation en temps réel ainsi que des mises à jour en un clic dans la barre de menu, sans frais | Une fenêtre ouverte affiche l’icône standard de Claude ; sur Mac, la mise à jour de Claude ferme tous les comptes un instant (ils se rouvrent automatiquement) ; l’utilisation en temps réel lit la connexion enregistrée de chaque compte, donc macOS demande une fois l’accès au trousseau |
| [claude-multiprofile](https://github.com/jmdarre-v/claude-multiprofile) | Outil npm ; profils Desktop et Claude Code séparés, commande `doctor` | vous voulez que chaque compte soit isolé dès le départ, Claude Code inclus | Nécessite Node.js ; une compétence ajoutée à un profil doit être copiée ou liée vers les autres |
| [claude-fix](https://github.com/sarhej/claude-fix) | Script shell avec des lanceurs isolés et un routeur de connexion optionnel | vous voulez des lanceurs isolés installés via Homebrew | Une fenêtre ouverte affiche l’icône standard de Claude dans le Dock ; les liens de connexion peuvent atteindre la mauvaise fenêtre si le routeur est désactivé |
| [Duplex](https://github.com/bnimit/duplex) | Application SwiftUI pour toute application Electron | vous voulez une interface graphique et d’autres applications Electron | Seule la première copie est gratuite, les autres nécessitent une licence à 9 $ ; chaque copie est re-signée sur votre Mac et conserve sa connexion sous une clé fixe au lieu du trousseau macOS |
| [claude-desktop-twins](https://github.com/dakiquang/claude-desktop-twins) | CLI Bash via Homebrew qui crée une copie re-signée de Claude.app par compte avec son propre identifiant de bundle ; une application payante de la barre de menu (Premium) en complément | vous voulez que chaque compte soit une application Mac distincte avec son propre icône dans le Dock, son entrée Cmd-Tab et ses notifications | Les copies ne se mettent pas à jour automatiquement dans le CLI gratuit, il faut donc les reconstruire après chaque mise à jour de Claude ; les passkeys ne fonctionnent pas dans les copies ; la barre de menu, l’utilisation par compte et les mises à jour en un clic sont dans Premium (9,99 $), dont les rafraîchissements d’utilisation passent par Claude Code et consomment un peu de la limite |
| [claude-desktop-clone](https://github.com/vodongha/claude-desktop-clone) | PowerShell, pour Windows ; les profils partagent Claude Code par défaut | vous n’utilisez que Windows | Cowork ne fonctionne que dans un seul profil à la fois |

## FAQ

<details>
<summary>Deux comptes en même temps, compétences partagées et <code>CLAUDE.md</code>, sessions entre les comptes, Terminal, l’icône du Dock, lanceurs défectueux, désinstallation et si c’est officiel</summary>

### Comment utiliser deux comptes Claude en même temps ?

Exécutez `claude-multi-desktop add Work`, ouvrez **Claude Work** et connectez-vous avec l’adresse e-mail du deuxième compte. Ouvrez le lien envoyé par e-mail sur votre téléphone et saisissez le code affiché dans la fenêtre de Claude Work. Votre premier compte continue de fonctionner dans sa propre fenêtre, et les deux restent ouverts côte à côte.

### Comment exécuter deux comptes Claude Desktop sur Windows ?

Exécutez les [lignes d’installation](#démarrage-rapide) dans PowerShell, ouvrez un nouveau terminal et exécutez `claude-multi-desktop add Work`. Claude Work apparaît alors dans le menu Démarrer et s’ouvre dans sa propre fenêtre avec sa propre connexion. Fonctionne sur Windows 10 et 11. L’application de la barre de menu, le suivi de l’utilisation en direct et les mises à jour en un clic sont réservés à macOS. [Guide pas à pas](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-windows.html)

### Comment exécuter deux comptes Claude Desktop sur Linux ?

Exécutez les [lignes d’installation](#démarrage-rapide) dans un terminal, puis `claude-multi-desktop add Work`. Claude Work apparaît alors dans le menu des applications et s’ouvre dans sa propre fenêtre avec sa propre connexion. Il est testé sur Ubuntu 22.04 et 24.04 avec Claude Desktop depuis le paquet d’Anthropic. L’application de la barre de menu, le suivi de l’utilisation en direct et les mises à jour en un clic sont réservés à macOS. [Guide détaillé](https://jackson-cmd.github.io/claude-multi-desktop/guides/two-claude-accounts-on-linux.html)

### Pourquoi l’ouverture d’une deuxième instance de Claude ne fait-elle qu’afficher la même fenêtre ?

Claude Desktop n’autorise qu’une seule instance en cours d’exécution par dossier de données. Un lanceur de cet outil démarre Claude avec un dossier de données différent, ce qui ouvre une deuxième fenêtre indépendante.

### Mes compétences Claude Code, `CLAUDE.md` et serveurs MCP fonctionnent-ils dans chaque compte ?

Oui. Chaque compte lit le même `~/.claude`, donc ils sont tous disponibles partout, et une modification apportée dans un compte apparaît dans les autres la prochaine fois qu’une session démarre. L’exception concerne un compte que vous [gardez indépendant](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate).

### Puis-je garder les sessions et la mémoire de Claude Code de deux comptes indépendantes ?

Oui. Dans Paramètres → Comptes, cochez **Keep sessions and setup separate from my other accounts** (Conserver les sessions et la configuration de Claude Code indépendantes de mes autres comptes), ou exécutez `claude-multi-desktop separate Work`. Le compte a alors ses propres sessions, mémoire, compétences, `CLAUDE.md`, paramètres et serveurs MCP. Décochez cette option, ou exécutez `share Work`, pour partager à nouveau. [Détails](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#keep-an-account-separate)

### Les sessions Claude Code de différents comptes Claude peuvent-elles communiquer entre elles ?

Oui, si les deux comptes partagent Claude Code. Le nom d’une session est son adresse : copiez le nom d’une session dans un compte (depuis la barre de menu ou `claude-multi-desktop peers`) et demandez à une session dans un autre compte de lui envoyer un message ou de reprendre son travail. Cela utilise les outils `ListAgents` et `SendMessage` de Claude Code, et les réponses reviennent automatiquement. Voir [Les sessions communiquent entre les comptes](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#sessions-talk-across-accounts).

### Ai-je besoin du Terminal ?

Sur un Mac, non. L’application de la barre de menu (dans le programme d’installation (.pkg) et l’image disque (.dmg), voir [Installation](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)) ajoute un compte avec un nom et un style d’icône, puis ouvre sa fenêtre ; la fenêtre des paramètres permet de le renommer, de modifier son icône et sa couleur, ou de le supprimer. La ligne de commande fait de même et permet en plus d’en créer un script. Sur Windows et Linux, vous ajoutez un compte avec une commande, puis vous l’ouvrez depuis le menu.

### Pourquoi une fenêtre ouverte affiche-t-elle l’icône normale de Claude ?

L’icône personnalisée appartient au lanceur. Une fois la fenêtre ouverte, son icône et son nom dans le Dock ou la barre des tâches proviennent de Claude, et cet outil ne modifie jamais Claude. Lancez les comptes depuis les lanceurs, qui ont leurs propres icônes.

### Un lanceur ne s’ouvre plus. Que s’est-il passé ?

Un lanceur retient l’emplacement de Claude.app au moment de sa création. Si vous déplacez ou réinstallez Claude.app ailleurs, `list` affiche le lanceur comme `broken` et `claude-multi-desktop doctor --fix` le redirige vers le nouvel emplacement. Les connexions et les discussions ne sont pas modifiées.

### Cela modifie-t-il, copie-t-il ou re-signe-t-il Claude ?

Non. Les lanceurs ouvrent simplement le Claude que vous avez déjà installé, avec un indicateur public Electron. Les mises à jour propres à Claude continuent de fonctionner pour chaque compte.

### Comment supprimer un compte ou désinstaller ?

Dans l'application de la barre de menu, ouvrez Settings → Accounts, sélectionnez le compte et choisissez **Remove Account…** ; cochez *Also delete its sign-in and chats on this Mac* pour supprimer un compte auquel vous vous êtes connecté par erreur. Dans le Terminal, `claude-multi-desktop remove Work` supprime le lanceur, et `remove Work --delete-data` supprime également le dossier de ce compte. Pour désinstaller l'outil, supprimez vos lanceurs puis supprimez la commande selon la méthode d'installation utilisée (par exemple `brew uninstall claude-multi-desktop` ; les étapes pour le programme d'installation (.pkg) Mac se trouvent sous [Install](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#install)). Votre premier compte n'est jamais touché.

### Est-ce un outil officiel d’Anthropic ?

Non. Il s’agit d’un projet open-source indépendant qui n’est pas affilié à Anthropic ni approuvé par cette dernière. « Claude » est une marque déposée d’Anthropic. Chaque compte auquel vous vous connectez reste soumis aux conditions d’utilisation d’Anthropic ; voir le [déni de responsabilité](#avertissement).

</details>

## Avertissement

claude-multi-desktop est un projet open-source indépendant. Il n'est pas affilié à, approuvé par ou soutenu par Anthropic. « Claude » et « Claude Desktop » sont des marques déposées d'Anthropic.

**Utilisation prévue.** L’outil est conçu pour une seule personne qui garde un compte Claude personnel et un compte professionnel ouverts côte à côte, comme décrit dans [À qui il s’adresse](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/docs/guide.md#who-it-is-for). Toute autre utilisation, comme l’exécution d’autres types de profils, est en dehors de son usage prévu et entièrement à vos propres risques.

**Utilisation acceptable.** Utilisez cet outil uniquement à des fins légitimes et uniquement avec des comptes Claude auxquels vous avez le droit d’accéder. Ne l’utilisez pas :

- pour contourner les limites d’utilisation, c’est-à-dire pour frauder, exploiter, mutualiser ou étendre les limites d’utilisation, les limites de débit ou les restrictions de forfait, par exemple en basculant vers un autre compte pour continuer à travailler après avoir atteint la limite d’un compte. Ce projet ne prend pas en charge une telle utilisation ;
- pour partager des comptes ou des connexions avec d’autres personnes, ou pour utiliser des comptes qui ne vous appartiennent pas ;
- pour toute action non autorisée par les Conditions d’utilisation pour les consommateurs, les Conditions commerciales ou la Politique d’utilisation d’Anthropic, ou par les règles de votre employeur.

Vous êtes responsable de la manière dont vous utilisez vos comptes. Anthropic peut restreindre ou fermer les comptes qui enfreignent ses conditions, et les auteurs de ce projet déclinent toute responsabilité à cet égard ou pour toute autre conséquence liée à son utilisation. Le logiciel est fourni « en l’état », sans garantie d’aucune sorte (voir [LICENCE](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)).

## Développement

`bash tests/test.sh` exécute les tests dans un dossier personnel temporaire avec une version fictive de Claude.app. Ils créent, listent, réparent et suppriment des lanceurs, vérifient l’icône et le fichier plist, ferment les processus de la version fictive de Claude et associent de fausses sessions à des comptes, sans jamais ouvrir Claude. `tests/test_linux.sh` et `tests/test_windows.ps1` font de même sur Linux et Windows. L’intégration continue (CI) exécute ces trois scripts, ainsi que ShellCheck. `tests/real_linux.sh` et `tests/real_windows.ps1` s’exécutent dans CI avec la vraie application Claude Desktop, sans connexion. La démonstration en haut de page est extraite de [`demo/demo.html`](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/demo/demo.html) et régénérée avec `python3 demo/render.py`.

[Journal des modifications](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/CHANGELOG.md) · [Licence MIT](https://github.com/jackson-cmd/claude-multi-desktop/blob/main/LICENSE)
