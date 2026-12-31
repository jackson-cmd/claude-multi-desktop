# claude-multi-desktop for Windows: run several Claude Desktop accounts side by side.
# Every account keeps its own sign-in and chats; Claude Code in every account shares one .claude folder, except in the
# accounts you make separate, which get a Claude Code folder of their own. On macOS and Linux, the script
# claude-multi-desktop next to this file does the same.
# https://github.com/jackson-cmd/claude-multi-desktop  -  MIT License  -  not affiliated with Anthropic
# Works with the Windows PowerShell 5.1 that comes with Windows, and with PowerShell 7. Plain ASCII on purpose: 5.1
# misreads anything else in a file without a byte order mark.
$ErrorActionPreference = 'Stop'
$Version = '0.3.0'

$Home_ = $env:USERPROFILE
$Data = Join-Path $env:LOCALAPPDATA 'Claude-Data'      # Claude's own data folder; see Get-Folder for Windows 10
$Own = Join-Path $Home_ '.claude-multi-desktop'        # this script's copy for the shortcuts, the icons, the list of accounts
$List = Join-Path $Own 'accounts.json'
$Shortcuts = if ($env:CMD_APPS_DIR) { $env:CMD_APPS_DIR } else { [Environment]::GetFolderPath('Programs') }
$Note = '.claude-multi-desktop'                        # in a separate account's Claude Code folder; see Get-CodeHome
$Palette = '3B6FD8', '2E9D6A', '7A5AE0', '1F9AA8', 'D2504B', 'C98A12', 'C8508A', '5C6470'
# In a session of a separate account, CLAUDE_CONFIG_DIR names that account's own folder, not the one the others share.
if ($env:CLAUDE_CONFIG_DIR -and (Test-Path -LiteralPath (Join-Path $env:CLAUDE_CONFIG_DIR $Note))) { $env:CLAUDE_CONFIG_DIR = $null }
$Shared = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $Home_ '.claude' }
$SharedJson = if ($env:CLAUDE_CONFIG_DIR) { Join-Path $env:CLAUDE_CONFIG_DIR '.claude.json' } else { Join-Path $Home_ '.claude.json' }

function Die($text) {
  if ($script:FromShortcut) { # it has no console to read
    Add-Type -AssemblyName System.Windows.Forms
    [void][Windows.Forms.MessageBox]::Show($text, 'claude-multi-desktop')
  } else { [Console]::Error.WriteLine("claude-multi-desktop: $text") }
  exit 1
}
function Short($path) { if ($path -and $path.StartsWith("$Home_\", 'OrdinalIgnoreCase')) { '~' + $path.Substring($Home_.Length) } else { $path } }
function Save-Text($path, $text) { [IO.File]::WriteAllText($path, $text, (New-Object Text.UTF8Encoding $false)) }

$Usage = @'
claude-multi-desktop: run several Claude Desktop accounts side by side on Windows.

Usage:
  claude-multi-desktop add NAME [--icon PICTURE] [--color HEX]
                                    Put "Claude NAME" in the Start menu, with its own sign-in
  claude-multi-desktop add NAME --default
                                    The same for the account you already use
  claude-multi-desktop icon NAME [--icon letter|PICTURE] [--color HEX]
                                    Give it a new icon or colour
  claude-multi-desktop rename NAME NEW
                                    Rename it; its sign-in and chats stay
  claude-multi-desktop separate NAME [--empty]
                                    Give that account its own Claude Code: sessions, memory, skills,
                                    CLAUDE.md, settings and MCP servers. It starts with a copy of the
                                    shared setup (--empty: with nothing) and keeps its own sessions
  claude-multi-desktop share NAME   Let that account use the shared .claude folder again
  claude-multi-desktop list         Show your accounts and which are open
  claude-multi-desktop open NAME    Open that account's window
  claude-multi-desktop quit NAME... | --all
                                    Quit Claude in those accounts, or in every account. Closing its
                                    window only hides Claude in the notification area
  claude-multi-desktop status       Claude's version, and for every account whether it is open and the
                                    usage Claude last recorded for it
  claude-multi-desktop peers        Show the Claude Code sessions running in every account
  claude-multi-desktop doctor [--fix]
                                    Check every account's shortcut; --fix repairs them
  claude-multi-desktop remove NAME [--delete-data] [--yes]
                                    Remove a shortcut; --delete-data also deletes its sign-in and chats
  claude-multi-desktop install      Make the command claude-multi-desktop work in every new terminal
  claude-multi-desktop version | help

Each new account keeps its sign-in and chats in a folder Claude-NAME, which "list" shows. Claude Code in every account
reads the same .claude folder in your user folder, so skills, CLAUDE.md, memory and MCP servers are shared and sessions
in different accounts can message each other. An account you make separate has all of that to itself, in .claude-NAME.

Unofficial; not affiliated with Anthropic. For legitimate use only, with accounts you are entitled to use. Do not use it
to get around usage limits or to share accounts.
'@

# ---- Claude Desktop

function Get-Package {
  if (-not $script:Package) {
    # PowerShell 7 cannot load Windows' Appx module itself on Windows 10; it can borrow it from Windows PowerShell.
    if ($PSVersionTable.PSVersion.Major -ge 7 -and -not (Get-Module Appx)) { Import-Module Appx -UseWindowsPowerShell -WarningAction SilentlyContinue }
    $script:Package = Get-AppxPackage -Name Claude | Sort-Object { [version]$_.Version } | Select-Object -Last 1
  }
  $script:Package
}
function Find-Claude { # the path has Claude's version in it, so it is looked up each time an account opens
  if ($env:CLAUDE_APP) { if (Test-Path -LiteralPath $env:CLAUDE_APP) { return $env:CLAUDE_APP } else { return $null } }
  $p = Get-Package
  if ($p) { $exe = Join-Path $p.InstallLocation 'app\Claude.exe'; if (Test-Path -LiteralPath $exe) { return $exe } }
}
function Require-Claude { $exe = Find-Claude; if (-not $exe) { Die 'Claude Desktop is not installed: https://claude.ai/download (the version from there; set CLAUDE_APP to use another Claude.exe)' }; $exe }

function Test-InsideClaude { # Windows redirects what a program started by Claude writes to AppData, the Start menu included
  if (-not ('Cmd.Pkg' -as [type])) {
    Add-Type -Namespace Cmd -Name Pkg -MemberDefinition '[DllImport("kernel32.dll", CharSet = CharSet.Unicode)] public static extern int GetCurrentPackageFullName(ref int length, System.Text.StringBuilder name);'
  }
  $n = 256; $s = New-Object Text.StringBuilder $n
  ([Cmd.Pkg]::GetCurrentPackageFullName([ref]$n, $s) -eq 0) -and $s.ToString().StartsWith('Claude_')
}
function Require-OwnShell { if (Test-InsideClaude) { Die 'run this in a PowerShell window of your own: from inside Claude, Windows would hide the shortcut from the Start menu' } }

# ---- the accounts: name, folder ("" for the one Claude opens the normal way), colour, icon (letter or picture)

function Get-Accounts {
  if (-not (Test-Path -LiteralPath $List)) { return @() }
  @(Get-Content -LiteralPath $List -Raw -Encoding UTF8 | ConvertFrom-Json | ForEach-Object { $_ })
}
function Save-Accounts($accounts) {
  [void](New-Item -ItemType Directory -Force $Own)
  Save-Text $List (ConvertTo-Json @($accounts | Sort-Object name))
}
function Get-Account($name) { Get-Accounts | Where-Object { $_.name -eq $name } | Select-Object -First 1 }
function Require-Account($name) { $a = Get-Account $name; if (-not $a) { Die "no account named '$name' (see: claude-multi-desktop list)" }; $a }
function Get-Folder($account) { # where the account's data is
  $p = if ($env:CLAUDE_APP) { $null } else { Get-Package }
  $family = if ($p) { $p.PackageFamilyName } else { 'Claude_pzs8sxrjxfjjc' }
  $name = if ($account.folder) { $account.folder } else { $family.ToLower() }
  # Windows 10 keeps what an app from a package writes to AppData in a folder of that package, and shows it only to the app.
  $cache = Join-Path $env:LOCALAPPDATA "Packages\$family\LocalCache"
  $places = @((Join-Path $Data $name), (Join-Path $cache "Local\Claude-Data\$name"))
  if (-not $account.folder) { $places += Join-Path $cache 'Roaming\Claude' }
  foreach ($d in $places) { if (Test-Path -LiteralPath (Join-Path $d 'Local State')) { return $d } }
  foreach ($d in $places) { if (Test-Path -LiteralPath $d) { return $d } }
  if ($p -and [Environment]::OSVersion.Version.Build -lt 22000) { $places[1] } else { $places[0] }   # where Claude is going to put it
}
function Get-Argument($account) { if ($account.folder) { '--user-data-dir="{0}"' -f (Join-Path $Data $account.folder) } }

# ---- a separate account's Claude Code folder. A note in it says whose it is, so the choice outlives the shortcut:
# line 1 is the name of the account folder, line 2 "separate", or "shared" once the account went back to .claude.

function Get-CodeHome($account, [switch]$Any) {
  if (-not $account.folder) { return }
  foreach ($d in Get-ChildItem -LiteralPath $Home_ -Directory -Force -Filter '.claude-*') {
    $n = Join-Path $d.FullName $Note
    if (-not (Test-Path -LiteralPath $n -PathType Leaf)) { continue }
    $line = @(Get-Content -LiteralPath $n)
    if ($line[0] -eq $account.folder -and ($Any -or $line[1] -eq 'separate')) { return $d.FullName }
  }
}
function Write-Note($dir, $account, $state) { Save-Text (Join-Path $dir $Note) "$($account.folder)`n$state`n" }

function Get-McpServers($file) { # the mcpServers of a .claude.json as JSON text; its other keys can differ only in case, which ConvertFrom-Json refuses
  $text = [IO.File]::ReadAllText($file)
  if ($PSVersionTable.PSVersion.Major -ge 7) {
    $value = New-Object System.Text.Json.JsonElement
    if ([System.Text.Json.JsonDocument]::Parse($text).RootElement.TryGetProperty('mcpServers', [ref]$value)) { return $value.GetRawText() }
  } else {
    Add-Type -AssemblyName System.Web.Extensions
    $json = New-Object Web.Script.Serialization.JavaScriptSerializer; $json.MaxJsonLength = [int]::MaxValue
    $all = $json.DeserializeObject($text)
    if ($all.ContainsKey('mcpServers')) { return $json.Serialize($all['mcpServers']) }
  }
}

function Copy-Into($from, $to) { # a folder's content; files of the same name are replaced
  [void](New-Item -ItemType Directory -Force $to)
  Get-ChildItem -LiteralPath $from -Force | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $to -Recurse -Force }
}
function Copy-Setup($to) { # everything but sessions, history and sign-ins
  foreach ($i in 'CLAUDE.md', 'settings.json', 'keybindings.json', 'skills', 'commands', 'agents', 'hooks', 'rules', 'output-styles', 'plugins') {
    $from = Join-Path $Shared $i
    if (Test-Path -LiteralPath $from -PathType Container) { Copy-Into $from (Join-Path $to $i) }
    elseif (Test-Path -LiteralPath $from) { Copy-Item -LiteralPath $from -Destination $to }
  }
  # Claude Code records where each plugin is with its full path; point those at the copy.
  $old = Join-Path $Shared 'plugins'; $new = Join-Path $to 'plugins'
  foreach ($f in Get-ChildItem -Path (Join-Path $new '*.json') -ErrorAction SilentlyContinue) {
    $text = [IO.File]::ReadAllText($f.FullName)
    foreach ($s in '\\', '\', '/') { $text = $text.Replace($old.Replace('\', $s), $new.Replace('\', $s)) }
    Save-Text $f.FullName $text
  }
  foreach ($m in Get-ChildItem -Path (Join-Path $Shared 'projects\*\memory') -Directory -ErrorAction SilentlyContinue) { # memory is next to each project's sessions
    Copy-Into $m.FullName (Join-Path $to "projects\$($m.Parent.Name)\memory")
  }
  if (Test-Path -LiteralPath $SharedJson) { # MCP servers added for every project, without the sign-in details around them
    $servers = Get-McpServers $SharedJson
    if ($servers -and $servers -ne '{}') { Save-Text (Join-Path $to '.claude.json') "{""mcpServers"": $servers}" }
  }
}

function Test-Newer($from, $to) { (-not (Test-Path -LiteralPath $to)) -or ((Get-Item -LiteralPath $from).LastWriteTimeUtc -gt (Get-Item -LiteralPath $to).LastWriteTimeUtc) }
# Bring the account's own sessions and scheduled tasks from one Claude Code folder to another, so that they open there.
# Claude Desktop lists them in the account folder by id; their text is in the Claude Code folder. Nothing is deleted from
# $from, and a newer copy in $to is kept. Returns how many sessions were brought.
function Copy-Sessions($account, $from, $to) {
  $n = 0; $lists = Join-Path (Get-Folder $account) 'claude-code-sessions'
  if (-not (Test-Path -LiteralPath $lists)) { return 0 }
  $text = @(Get-ChildItem -LiteralPath $lists -Recurse -File -Filter '*.json' | ForEach-Object { [IO.File]::ReadAllText($_.FullName) }) -join "`n"
  $ids = @{}; [regex]::Matches($text, '"cliSessionId"\s*:\s*"([A-Za-z0-9-]+)"') | ForEach-Object { $ids[$_.Groups[1].Value] = 1 }
  $tasks = @{}; [regex]::Matches($text, 'scheduled-tasks[\\/]+([A-Za-z0-9._-]+)[\\/]+SKILL\.md"') | ForEach-Object { $tasks[$_.Groups[1].Value] = 1 }
  foreach ($f in Get-ChildItem -Path (Join-Path $from 'projects\*\*.jsonl') -File -ErrorAction SilentlyContinue) {
    $id = $f.BaseName; $dir = Join-Path $to "projects\$($f.Directory.Name)"; $target = Join-Path $dir $f.Name
    if (-not $ids.ContainsKey($id) -or -not (Test-Newer $f.FullName $target)) { continue }
    [void](New-Item -ItemType Directory -Force $dir)
    Copy-Item -LiteralPath $f.FullName -Destination $target -Force
    # What its subagents wrote, long tool output, and the file versions that rewinding goes back to.
    foreach ($p in @(@((Join-Path $f.DirectoryName $id), (Join-Path $dir $id)), @((Join-Path $from "file-history\$id"), (Join-Path $to "file-history\$id")))) {
      if (Test-Path -LiteralPath $p[0] -PathType Container) { Copy-Into $p[0] $p[1] }
    }
    $n++
  }
  foreach ($t in $tasks.Keys) {
    $a = Join-Path $from "scheduled-tasks\$t"; $b = Join-Path $to "scheduled-tasks\$t"
    if ((Test-Path -LiteralPath "$a\SKILL.md") -and (Test-Newer "$a\SKILL.md" "$b\SKILL.md")) { Copy-Into $a $b }
  }
  $n
}

# ---- running accounts

function Get-Running { # Claude's main processes: @{ Id; Folder }, Folder "" when Claude was opened the normal way. Claude Code is a claude.exe too.
  Get-CimInstance Win32_Process -Filter "Name='claude.exe'" | Where-Object {
    $_.CommandLine -and $_.CommandLine -notmatch ' --type=' -and
    ($_.ExecutablePath -like '*\WindowsApps\Claude_*\app\claude.exe' -or ($env:CLAUDE_APP -and $_.ExecutablePath -eq $env:CLAUDE_APP))
  } | ForEach-Object {
    $dir = if ($_.CommandLine -match '--user-data-dir="([^"]*)"') { $Matches[1] } elseif ($_.CommandLine -match '"--user-data-dir=([^"]*)"') { $Matches[1] } `
           elseif ($_.CommandLine -match '--user-data-dir=(\S+)') { $Matches[1] } else { '' }
    New-Object psobject -Property @{ Id = [int]$_.ProcessId; Folder = $dir.TrimEnd('\') }
  }
}
function Select-Running($running, $account) {
  $dir = if ($account.folder) { Join-Path $Data $account.folder } else { '' }
  @($running | Where-Object { $_ -and $_.Folder -eq $dir } | ForEach-Object { $_.Id })
}
function Test-Open($account) { (Select-Running (Get-Running) $account).Count -gt 0 }

function Set-Env($name, $value) { # no value removes it; [Environment]::SetEnvironmentVariable would leave an empty one behind in PowerShell 7
  if ($value) { Set-Item -LiteralPath "env:$name" $value } else { Remove-Item -LiteralPath "env:$name" -ErrorAction SilentlyContinue }
}
function Start-Claude($exe, $argument) {
  $start = @{ FilePath = $exe }; if ($argument) { $start.ArgumentList = $argument }
  try { Start-Process @start; return } catch { if ($env:CLAUDE_APP) { throw } }
  # Windows 10 refuses to start a program inside an app package by its path. Claude comes with a second name for that.
  $start.FilePath = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\claude-desktop.exe'
  try { Start-Process @start } catch { Die "Windows did not start Claude: $($_.Exception.Message) Check that claude-desktop.exe is on in Settings, under App execution aliases." }
}
function Start-Account($account) {
  $exe = Require-Claude; $code = Get-CodeHome $account
  # The new window gets this process's variables: the account's Claude Code folder, and nothing that marks a Claude Code session.
  $set = @{ CLAUDE_CONFIG_DIR = $(if ($code) { $code } else { $env:CLAUDE_CONFIG_DIR }); CLAUDECODE = $null; CLAUDE_CODE_ENTRYPOINT = $null; ELECTRON_RUN_AS_NODE = $null }
  $before = @{}
  foreach ($k in $set.Keys) { $before[$k] = [Environment]::GetEnvironmentVariable($k); Set-Env $k $set[$k] }
  try { Start-Claude $exe (Get-Argument $account) }
  finally { foreach ($k in $before.Keys) { Set-Env $k $before[$k] } }
}

function Stop-Gently($ids) { # what Windows tells a program when you sign out: save your work and end. Closing the window would only hide Claude.
  if (-not ('Cmd.End' -as [type])) {
    Add-Type @'
using System; using System.Runtime.InteropServices;
namespace Cmd { public static class End {
  delegate bool Each(IntPtr window, IntPtr x);
  [DllImport("user32.dll")] static extern bool EnumWindows(Each each, IntPtr x);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr window, out uint id);
  [DllImport("user32.dll")] static extern IntPtr SendMessageTimeout(IntPtr window, uint message, IntPtr w, IntPtr l, uint flags, uint ms, out IntPtr answer);
  public static void Session(uint process) {
    EnumWindows(delegate(IntPtr window, IntPtr x) {
      uint id; IntPtr answer; GetWindowThreadProcessId(window, out id);
      if (id == process) {
        bool asked = SendMessageTimeout(window, 0x11, IntPtr.Zero, (IntPtr)1, 2, 5000, out answer) != IntPtr.Zero;   // WM_QUERYENDSESSION
        if (asked && answer != IntPtr.Zero) SendMessageTimeout(window, 0x16, (IntPtr)1, (IntPtr)1, 2, 5000, out answer);  // WM_ENDSESSION
      }
      return true;
    }, IntPtr.Zero);
  } } }
'@
  }
  foreach ($i in $ids) { [Cmd.End]::Session([uint32]$i) }
}

# ---- shortcuts and icons

function Get-ShortcutPath($name) { Join-Path $Shortcuts "Claude $name.lnk" }
function Get-IconPath($name) { Join-Path $Own "icons\$name.ico" }
function Update-Copy { # the shortcuts run a copy of this script that stays when uvx or pip clears theirs away
  $to = Join-Path $Own 'claude-multi-desktop.ps1'
  [void](New-Item -ItemType Directory -Force $Own)
  if ($PSCommandPath -ne $to) { Copy-Item -LiteralPath $PSCommandPath -Destination $to -Force; Unblock-File -LiteralPath $to }
  $to
}
function Write-Shortcut($account) {
  $script = Update-Copy
  [void](New-Item -ItemType Directory -Force $Shortcuts)
  $s = (New-Object -ComObject WScript.Shell).CreateShortcut((Get-ShortcutPath $account.name))
  $s.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
  $s.Arguments = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}" open "{1}" --shortcut' -f $script, $account.name
  $s.WorkingDirectory = $Home_; $s.WindowStyle = 7; $s.Description = "Claude Desktop with the account $($account.name)"
  $icon = Get-IconPath $account.name; if (Test-Path -LiteralPath $icon) { $s.IconLocation = "$icon,0" }
  $s.Save()
}

function Write-Icon($account, $picture) { # a coloured square with the first letter, or the picture, in the sizes Windows shows
  Add-Type -AssemblyName System.Drawing
  $file = Get-IconPath $account.name; [void](New-Item -ItemType Directory -Force (Split-Path $file))
  $source = if ($picture) { [Drawing.Image]::FromFile($picture) }
  $images = foreach ($size in 256, 64, 48, 32, 16) {
    $bmp = New-Object Drawing.Bitmap $size, $size; $g = [Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.InterpolationMode = 'HighQualityBicubic'; $g.TextRenderingHint = 'AntiAliasGridFit'
    if ($source) {
      $k = $size / [Math]::Max($source.Width, $source.Height); $w = $source.Width * $k; $h = $source.Height * $k
      $g.DrawImage($source, [single](($size - $w) / 2), [single](($size - $h) / 2), [single]$w, [single]$h)
    } else {
      $m = [Math]::Floor($size * 0.04); $d = [single]($size * 0.38); $e = [single]($size - $m - $d - 1); $p = New-Object Drawing.Drawing2D.GraphicsPath
      $p.AddArc($m, $m, $d, $d, 180, 90); $p.AddArc($e, $m, $d, $d, 270, 90); $p.AddArc($e, $e, $d, $d, 0, 90); $p.AddArc($m, $e, $d, $d, 90, 90); $p.CloseFigure()
      $g.FillPath((New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml("#$($account.color)"))), $p)
      $f = New-Object Drawing.StringFormat; $f.Alignment = 'Center'; $f.LineAlignment = 'Center'
      $font = New-Object Drawing.Font 'Segoe UI', ([single]($size * 0.56)), ([Drawing.FontStyle]::Bold), ([Drawing.GraphicsUnit]::Pixel)
      $g.DrawString($account.name.Substring(0, 1).ToUpper(), $font, [Drawing.Brushes]::White, (New-Object Drawing.RectangleF 0, 0, $size, $size), $f)
    }
    $g.Dispose(); $png = New-Object IO.MemoryStream; $bmp.Save($png, [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
    , @($size, $png.ToArray())
  }
  if ($source) { $source.Dispose() }
  $out = New-Object IO.MemoryStream; $w = New-Object IO.BinaryWriter $out
  $w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$images.Count); $at = 6 + 16 * $images.Count
  foreach ($i in $images) {
    $w.Write([byte]($i[0] % 256)); $w.Write([byte]($i[0] % 256)); $w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]32)
    $w.Write([uint32]$i[1].Length); $w.Write([uint32]$at); $at += $i[1].Length
  }
  foreach ($i in $images) { $w.Write([byte[]]$i[1]) }
  [IO.File]::WriteAllBytes($file, $out.ToArray())
}

# ---- the commands

function Read-Options($rest, $flags, $values) { # -> @{ names = @(...); '--flag' = $true; '--value' = 'text' }
  $o = @{ names = @() }; $i = 0
  while ($i -lt $rest.Count) {
    $a = [string]$rest[$i]
    if ($flags -contains $a) { $o[$a] = $true }
    elseif ($values -contains $a) { $i++; if ($i -ge $rest.Count) { Die "$a needs a value" }; $o[$a] = [string]$rest[$i] }
    elseif ($a.StartsWith('-')) { Die "unknown option: $a" }
    else { $o.names += $a }
    $i++
  }
  $o
}
function One-Name($o, $usage) { if ($o.names.Count -ne 1) { Die "usage: claude-multi-desktop $usage   (quote names with spaces)" }; $o.names[0] }
function Test-Name($n) {
  if ($n -notmatch '\A[A-Za-z0-9][A-Za-z0-9 _-]{0,29}\z') { Die "name must be 1-30 letters, digits, spaces, '-' or '_', starting with a letter or digit: '$n'" }
  if ($n -match '[- ]?3p\z') { Die "names ending in '3p' clash with folders Claude Desktop creates itself" }
  if ($n.EndsWith(' ')) { Die 'name must not end with a space' }
}
function Read-Color($text, $name) {
  if (-not $text) { $sum = 0; foreach ($c in $name.ToCharArray()) { $sum = ($sum * 31 + [int]$c) % 65521 }; return $Palette[$sum % $Palette.Count] }
  $text = $text.TrimStart('#'); if ($text -notmatch '\A[0-9A-Fa-f]{6}\z') { Die '--color takes a hex colour such as 3B6FD8' }; $text.ToUpper()
}
function Read-Picture($text) {
  if (-not $text -or $text -eq 'letter') { return }
  if (-not (Test-Path -LiteralPath $text -PathType Leaf)) { Die "--icon: no such picture '$text' (or use letter)" }
  $full = (Resolve-Path -LiteralPath $text).ProviderPath
  Add-Type -AssemblyName System.Drawing
  try { [Drawing.Image]::FromFile($full).Dispose() } catch { Die "--icon: '$text' is not a picture Windows can read (PNG, JPEG, BMP or GIF)" }
  $full
}

function Invoke-Add($rest) {
  $o = Read-Options $rest @('--default') @('--color', '--icon'); $name = One-Name $o 'add NAME [--default] [--icon PICTURE] [--color HEX]'
  Test-Name $name; Require-OwnShell; [void](Require-Claude)
  $accounts = @(Get-Accounts); $folder = if ($o['--default']) { '' } else { "Claude-$name" }
  if ($accounts | Where-Object { $_.name -eq $name }) { Die "'$name' already exists (remove it first)" }
  $same = $accounts | Where-Object { $_.folder -eq $folder } | Select-Object -First 1
  if ($same) { Die "'$($same.name)' already opens that account" }
  $picture = Read-Picture $o['--icon']
  $a = New-Object psobject -Property @{ name = $name; folder = $folder; color = (Read-Color $o['--color'] $name); icon = $(if ($picture) { 'picture' } else { 'letter' }) }
  Write-Icon $a $picture; Write-Shortcut $a; Save-Accounts ($accounts + $a)
  "Created  Claude $name in the Start menu"
  "Account  $(Get-Folder $a)"
  $code = Get-CodeHome $a
  if ($code) { "Its own Claude Code in $(Short $code) is used again (share ""$name"" goes back to the shared one)." }
  if ($o['--default']) { 'It opens the account you already use, even while other accounts are open.' }
  else {
    "Next: claude-multi-desktop open ""$name""   (or click it in the Start menu) and log in with the other account's email."
    '      Claude emails a link: open it on your phone and type the code that page shows into the new window'
    "      (the link clicked on this computer, or Continue with Google, can land in another account's window)."
  }
}

function Invoke-Icon($rest) {
  $o = Read-Options $rest @() @('--color', '--icon'); $name = One-Name $o 'icon NAME [--icon letter|PICTURE] [--color HEX]'
  if (-not $o['--color'] -and -not $o['--icon']) { Die 'usage: claude-multi-desktop icon NAME [--icon letter|PICTURE] [--color HEX]' }
  $a = Require-Account $name; $picture = Read-Picture $o['--icon']
  if ($o['--color'] -and ($picture -or ($a.icon -eq 'picture' -and -not $o['--icon']))) { Die 'a picture icon has no colour; use --icon letter with --color' }
  Require-OwnShell
  if ($o['--color']) { $a.color = Read-Color $o['--color'] $name }
  $a.icon = if ($picture) { 'picture' } else { 'letter' }
  Write-Icon $a $picture; Write-Shortcut $a
  Save-Accounts (@(Get-Accounts | Where-Object { $_.name -ne $name }) + $a)
  "New icon for Claude $($a.name)"
}

function Invoke-Rename($rest) {
  $o = Read-Options $rest @() @(); if ($o.names.Count -ne 2) { Die 'usage: claude-multi-desktop rename NAME NEW-NAME' }
  $a = Require-Account $o.names[0]; $new = $o.names[1]; Test-Name $new; $old = $a.name
  if ($old -ceq $new) { Die 'the new name is the same as the old one' }
  if ($old -ne $new -and (Get-Account $new)) { Die "'$new' already exists" }
  Require-OwnShell
  $icon = Get-IconPath $old; $picture = $a.icon -eq 'picture' -and (Test-Path -LiteralPath $icon)
  Remove-Item -LiteralPath (Get-ShortcutPath $old) -Force -ErrorAction SilentlyContinue
  $others = @(Get-Accounts | Where-Object { $_.name -ne $old }); $a.name = $new
  if ($picture) { Move-Item -LiteralPath $icon -Destination (Get-IconPath $new) -Force } else { Remove-Item -LiteralPath $icon -Force -ErrorAction SilentlyContinue; Write-Icon $a }
  Write-Shortcut $a; Save-Accounts ($others + $a)
  "Renamed  Claude $old to Claude $new"
  "Account  $(Short (Get-Folder $a)) (unchanged, so its sign-in and chats are kept)"
}

function Get-OwnCodeTarget($command, $name) {
  $a = Require-Account $name
  if (-not $a.folder) { Die "the account Claude opens the normal way always uses $(Short $Shared); make your other accounts separate instead" }
  if (Test-Open $a) { Die "that account is open; quit it first (its running Claude Code sessions stop), then run $command again" }
  $a
}
function Invoke-Separate($rest) {
  $o = Read-Options $rest @('--empty') @(); $name = One-Name $o 'separate NAME [--empty]'; $a = Get-OwnCodeTarget 'separate' $name
  $dir = Get-CodeHome $a
  if ($dir) { "Claude $($a.name) already has its own Claude Code in $(Short $dir)"; return }
  $dir = Get-CodeHome $a -Any; $new = -not $dir
  if ($new) {
    # A name someone uses already (.claude-team made by hand, say) is left alone.
    $base = Join-Path $Home_ ('.claude-' + (($a.folder -replace '\AClaude-', '').ToLower() -replace '[^a-z0-9]', '-').TrimEnd('-')); $dir = $base; $i = 2
    while (Test-Path -LiteralPath $dir) { $dir = "$base-$i"; $i++ }
    [void](New-Item -ItemType Directory $dir)
  }
  try {
    if ($new -and -not $o['--empty']) { Copy-Setup $dir }
    $n = Copy-Sessions $a $Shared $dir
    Write-Note $dir $a 'separate'
  } catch { if ($new) { Remove-Item -LiteralPath $dir -Recurse -Force }; Die "could not copy to ${dir}: $($_.Exception.Message); nothing changed" }
  "Separate  Claude $($a.name) now has its own Claude Code in $(Short $dir)"
  if (-not $new) { 'Setup     the one it had there before' } elseif ($o['--empty']) { 'Setup     empty' }
  else { "Setup     a copy of $(Short $Shared); from now on a change in one does not reach the other" }
  "Sessions  $n of its own copied (the originals stay in $(Short $Shared))"
}
function Invoke-Share($rest) {
  $a = Get-OwnCodeTarget 'share' (One-Name (Read-Options $rest @() @()) 'share NAME'); $dir = Get-CodeHome $a
  if (-not $dir) { "Claude $($a.name) already uses the shared $(Short $Shared)"; return }
  [void](New-Item -ItemType Directory -Force $Shared)
  try { $n = Copy-Sessions $a $dir $Shared } catch { Die "could not copy the account's sessions to ${Shared}: $($_.Exception.Message); it stays separate" }
  Write-Note $dir $a 'shared'
  "Shared    Claude $($a.name) uses $(Short $Shared) again, with your other accounts"
  "Sessions  $n copied back"
  "Its own skills, memory and settings stay in $(Short $dir), unused, in case you separate it again."
}

function Invoke-List($rest) {
  $o = Read-Options $rest @('--names') @(); $accounts = @(Get-Accounts)
  if ($o['--names']) { return $accounts | ForEach-Object { $_.name } }
  $running = @(Get-Running); $line = '{0,-22} {1,-6} {2}'
  $line -f 'ACCOUNT', 'STATE', 'FOLDER'
  foreach ($a in $accounts) { $line -f "Claude $($a.name)", $(if ((Select-Running $running $a).Count) { 'open' } else { '-' }), (Short (Get-Folder $a)) }
  if (-not $accounts) { '(no accounts yet: claude-multi-desktop add Work)' }
}

function Invoke-Open($rest) {
  $o = Read-Options $rest @('--shortcut') @(); $script:FromShortcut = $o['--shortcut']
  Start-Account (Require-Account (One-Name $o 'open NAME'))
}

function Invoke-Quit($rest) {
  $o = Read-Options $rest @('--all') @(); $secs = if ($env:CMD_QUIT_WAIT) { [int]$env:CMD_QUIT_WAIT } else { 20 }
  if ([bool]$o['--all'] -eq [bool]$o.names.Count) { Die 'usage: claude-multi-desktop quit NAME...   or   claude-multi-desktop quit --all' }
  $running = @(Get-Running); $rows = @()
  if ($o['--all']) {
    $accounts = @(Get-Accounts)
    foreach ($r in $running) { # also accounts opened some other way
      $a = $accounts | Where-Object { $r.Folder -eq $(if ($_.folder) { Join-Path $Data $_.folder } else { '' }) } | Select-Object -First 1
      $rows += , @($(if ($a) { "Claude $($a.name)" } elseif ($r.Folder) { $r.Folder } else { 'Claude (default account)' }), @($r.Id))
    }
    if (-not $rows) { return 'No Claude window was open.' }
  } else { foreach ($n in $o.names) { $a = Require-Account $n; $rows += , @("Claude $($a.name)", @(Select-Running $running $a)) } }
  Stop-Gently ($rows | ForEach-Object { $_[1] })
  $end = (Get-Date).AddSeconds($secs); $ids = @($rows | ForEach-Object { $_[1] })
  while ((Get-Date) -lt $end -and @($ids | Where-Object { Get-Process -Id $_ -ErrorAction SilentlyContinue }).Count) { Start-Sleep -Milliseconds 100 }
  $stuck = $false
  foreach ($r in $rows) {
    if (-not $r[1].Count) { "Not open $($r[0])" }
    elseif (@($r[1] | Where-Object { Get-Process -Id $_ -ErrorAction SilentlyContinue }).Count) { $stuck = $true; "Running  $($r[0]): still open after ${secs}s" }
    else { "Quit     $($r[0])" }
  }
  if ($stuck) { Die 'a window may be asking you something (unsaved work, a running task); answer it and run quit again, or end it in Task Manager' }
}

function Get-Usage($account) { # percent of the 5-hour and the weekly limit, and when Claude recorded them
  $f = Join-Path (Get-Folder $account) 'plan-usage-history.json'
  if (-not (Test-Path -LiteralPath $f)) { return @('-', '-', '-') }
  try {
    $s = @(([IO.File]::ReadAllText($f) | ConvertFrom-Json).samples)[-1]
    $p = foreach ($v in $s.u.fh, $s.u.sd) { if ($null -eq $v) { '-' } else { '{0:0}%' -f [double]$v } }
    @($p[0], $p[1], ([DateTime]'1970-01-01').AddMilliseconds([double]$s.t).ToLocalTime().ToString('MMM d HH:mm', [Globalization.CultureInfo]::InvariantCulture))
  } catch { @('-', '-', '-') }
}
function Invoke-Status {
  $exe = Find-Claude; $p = if ($env:CLAUDE_APP) { $null } else { Get-Package }
  if ($exe) { "Claude $(if ($p) { $p.Version } else { '?' }) at $exe" } else { 'Claude Desktop is not installed: https://claude.ai/download' }
  ''
  $running = @(Get-Running); $accounts = @(Get-Accounts); $line = '{0,-22} {1,-7} {2,-7} {3,-6} {4}'
  if (-not $accounts) { return '(no accounts yet: claude-multi-desktop add Work)' }
  $line -f 'ACCOUNT', 'STATE', '5-HOUR', 'WEEK', 'RECORDED'
  foreach ($a in $accounts) { $u = Get-Usage $a; $line -f "Claude $($a.name)", $(if ((Select-Running $running $a).Count) { 'open' } else { '-' }), $u[0], $u[1], $u[2] }
  ''
  'Usage is the share of each plan limit that Claude Desktop last recorded for that account, at the time shown.'
}

function Invoke-Peers {
  $accounts = @(Get-Accounts); $rows = @(); $homes = @(@{ dir = $Shared; own = $null })
  if (-not ($accounts | Where-Object { -not $_.folder })) { $accounts += New-Object psobject -Property @{ name = 'default'; folder = '' } }
  foreach ($a in $accounts) { $c = Get-CodeHome $a; if ($c) { $homes += @{ dir = $c; own = $a } } }
  foreach ($h in $homes) {
    foreach ($f in Get-ChildItem -Path (Join-Path $h.dir 'sessions\*.json') -File -ErrorAction SilentlyContinue) {
      if ($f.BaseName -notmatch '\A\d+\z' -or -not (Get-Process -Id ([int]$f.BaseName) -ErrorAction SilentlyContinue)) { continue }
      try { $s = [IO.File]::ReadAllText($f.FullName) | ConvertFrom-Json } catch { continue }
      $id = ([string]$s.hostSessionId) -replace '\Alocal_', ''; $who = 'terminal'
      if ($id) {
        $who = '?'
        foreach ($a in $accounts) {
          $lists = Join-Path (Get-Folder $a) 'claude-code-sessions'
          if ((Test-Path -LiteralPath $lists) -and (Get-ChildItem -LiteralPath $lists -Recurse -File -Filter '*.json' | Select-String -SimpleMatch -Quiet -Pattern $id | Where-Object { $_ })) { $who = $a.name; break }
        }
      }
      $rows += New-Object psobject -Property @{ who = $who; status = $(if ($s.status) { $s.status } else { '-' }); name = $(if ($s.name) { $s.name } else { '(unnamed)' }) + $(if ($h.own) { '  (separate)' }) }
    }
  }
  if (-not $rows) { return 'No Claude Code sessions are running.' }
  '{0,-14} {1,-6} {2}' -f 'ACCOUNT', 'STATUS', 'SESSION'
  $rows | Sort-Object who, name | ForEach-Object { '{0,-14} {1,-6} {2}' -f $_.who, $_.status, $_.name }
  ''
  if ($homes.Count -gt 1) { "A separate account's sessions message only each other." }
  "A session's name is its address: give it to a session in another account to send it a message or hand it work."
}

function Invoke-Doctor($rest) {
  $o = Read-Options $rest @('--fix') @(); $fix = $o['--fix']; $bad = 0; $fixed = 0; $line = '  {0,-7} {1}'; $accounts = @(Get-Accounts)
  $exe = Find-Claude
  if ($exe) { $line -f 'ok', "Claude Desktop at $exe" } else { $bad++; $line -f 'PROBLEM', 'Claude Desktop is not installed: https://claude.ai/download' }
  if ($fix) { Require-OwnShell }
  $copy = Join-Path $Own 'claude-multi-desktop.ps1'
  foreach ($a in $accounts) {
    $path = Get-ShortcutPath $a.name; $why = $null
    if (-not (Test-Path -LiteralPath $path)) { $why = 'is not in the Start menu' }
    elseif (-not (Test-Path -LiteralPath $copy)) { $why = 'its shortcut starts a script that is gone' }
    elseif (-not (New-Object -ComObject WScript.Shell).CreateShortcut($path).Arguments.Contains("-File ""$copy"" open ""$($a.name)""")) { $why = 'its shortcut opens something else' }
    if ($why -and $fix) {
      if (-not (Test-Path -LiteralPath (Get-IconPath $a.name))) { $a.icon = 'letter'; Write-Icon $a }
      Write-Shortcut $a; $fixed++; $line -f 'fixed', "Claude $($a.name): $why; it has a new shortcut"
    } elseif ($why) { $bad++; $line -f 'PROBLEM', "Claude $($a.name): $why" }
    else { $c = Get-CodeHome $a; $line -f 'ok', "Claude $($a.name) opens $(Short (Get-Folder $a))$(if ($c) { ", with its own Claude Code in $(Short $c)" })" }
  }
  foreach ($d in Get-ChildItem -LiteralPath $Data -Directory -Filter 'Claude-*' -ErrorAction SilentlyContinue) {
    if (-not ($accounts | Where-Object { $_.folder -eq $d.Name })) { $line -f 'note', "$(Short $d.FullName) keeps a sign-in and chats but has no shortcut; bring it back: claude-multi-desktop add ""$($d.Name.Substring(7))""" }
  }
  ''
  if ($bad) { "$bad problem(s) found. Repair what can be repaired: claude-multi-desktop doctor --fix"; exit 1 }
  if ($fixed) { "Fixed $fixed problem(s); nothing else to fix." } else { 'No problems found.' }
}

function Invoke-Remove($rest) {
  $o = Read-Options $rest @('--delete-data', '--yes') @(); $a = Require-Account (One-Name $o 'remove NAME [--delete-data]'); $dir = Get-Folder $a; $code = $null
  if ($o['--delete-data']) {
    if (-not $a.folder) { Die 'refusing to delete your default Claude folder' }
    if (Test-Open $a) { Die 'that account is still open; quit it and run remove again' }
    $code = Get-CodeHome $a -Any
    if (-not $o['--yes']) {
      $reply = Read-Host "Delete $dir (sign-in and chats of ""$($a.name)"")$(if ($code) { " and $code (its own Claude Code: sessions, memory, skills)" })? Type the name to confirm"
      if ($reply -cne $a.name) { Die 'not deleted' }
    }
  }
  Remove-Item -LiteralPath (Get-ShortcutPath $a.name), (Get-IconPath $a.name) -Force -ErrorAction SilentlyContinue
  Save-Accounts @(Get-Accounts | Where-Object { $_.name -ne $a.name })
  "Removed  Claude $($a.name) from the Start menu"
  if (-not $o['--delete-data']) { return "Kept the account folder $dir (sign-in and chats). Add --delete-data to delete it." }
  foreach ($d in $code, $dir) { if ($d -and (Test-Path -LiteralPath $d)) { Remove-Item -LiteralPath $d -Recurse -Force; "Deleted  $d" } }
}

function Invoke-Install {
  Require-OwnShell; [void](Update-Copy)
  Save-Text (Join-Path $Own 'claude-multi-desktop.cmd') "@powershell -NoProfile -ExecutionPolicy Bypass -File ""%~dp0claude-multi-desktop.ps1"" %*`r`n"
  $path = [string][Environment]::GetEnvironmentVariable('Path', 'User')
  if (($path -split ';') -notcontains $Own) { [Environment]::SetEnvironmentVariable('Path', ($path.TrimEnd(';') + ";$Own").TrimStart(';'), 'User') }
  "Installed  $(Short $Own)"
  'Open a new terminal, then: claude-multi-desktop add Work'
}

$command = if ($args.Count) { [string]$args[0] } else { 'help' }
$rest = @($args | Select-Object -Skip 1)
try { switch ($command) {
  'add' { Invoke-Add $rest }
  { $_ -in 'list', 'ls' } { Invoke-List $rest }
  'icon' { Invoke-Icon $rest }
  { $_ -in 'rename', 'mv' } { Invoke-Rename $rest }
  'separate' { Invoke-Separate $rest }
  'share' { Invoke-Share $rest }
  'open' { Invoke-Open $rest }
  'quit' { Invoke-Quit $rest }
  'status' { Invoke-Status }
  'peers' { Invoke-Peers }
  'doctor' { Invoke-Doctor $rest }
  { $_ -in 'remove', 'rm' } { Invoke-Remove $rest }
  'install' { Invoke-Install }
  'update' { 'On Windows, Claude Desktop updates itself. If an update does not install, quit every account first: claude-multi-desktop quit --all' }
  'bar' { Die 'the menu bar app is for macOS; on Windows your accounts are in the Start menu' }
  { $_ -in 'version', '--version', '-v' } { "claude-multi-desktop $Version" }
  { $_ -in 'help', '--help', '-h' } { $Usage }
  default { [Console]::Error.WriteLine($Usage); exit 2 }
} } catch { Die $_.Exception.Message }
