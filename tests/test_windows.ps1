# Tests for claude-multi-desktop.ps1. They run in throwaway folders with a stand-in for Claude Desktop and never open
# Claude; tests/real_windows.ps1 does the same with the real one. Give the PowerShell to test as -Shell.
param([string]$Shell = 'powershell')
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot; $tool = Join-Path $root 'claude-multi-desktop.ps1'
$T = Join-Path ([IO.Path]::GetTempPath()) ("cmd-" + [guid]::NewGuid().ToString('N').Substring(0, 8)); $U = "$T\user"
$env:USERPROFILE = $U; $env:LOCALAPPDATA = "$U\AppData\Local"; $env:CMD_APPS_DIR = "$T\menu"; $env:CLAUDE_APP = "$T\app\claude.exe"; $env:CLAUDE_CONFIG_DIR = $null
New-Item -ItemType Directory "$T\app", "$U\AppData\Local" | Out-Null
$D = "$U\AppData\Local\Claude-Data"
# The stand-in writes down the Claude Code folder it was given, hides when its window is closed, and ends with the session.
[IO.File]::WriteAllText("$T\claude.cs", @'
using System; using System.IO; using System.Windows.Forms;
class Claude : Form {
  protected override void WndProc(ref Message m) {
    if (m.Msg == 0x11) { m.Result = (IntPtr)(File.Exists(Environment.GetEnvironmentVariable("USERPROFILE") + "\\stubborn") ? 0 : 1); return; }
    if (m.Msg == 0x16 && m.WParam != IntPtr.Zero) Environment.Exit(0);
    if (m.Msg == 0x10) { Hide(); return; }
    base.WndProc(ref m); }
  [STAThread] static void Main(string[] a) {
    string dir = Environment.GetEnvironmentVariable("LOCALAPPDATA") + "\\Claude-Data\\claude_pzs8sxrjxfjjc";
    foreach (string x in a) if (x.StartsWith("--user-data-dir=")) dir = x.Substring(16);
    Directory.CreateDirectory(dir); File.WriteAllText(dir + "\\started-with", Environment.GetEnvironmentVariable("CLAUDE_CONFIG_DIR") ?? "shared");
    Timer t = new Timer(); t.Interval = 90000; t.Tick += delegate { Environment.Exit(0); }; t.Start(); Application.Run(new Claude()); } }
'@)
& "$env:SystemRoot\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /out:"$T\app\claude.exe" "$T\claude.cs"

$script:pass = 0; $script:fail = 0; $script:out = ''
function Run { $ErrorActionPreference = 'Continue'; $script:out = (& $Shell -NoProfile -ExecutionPolicy Bypass -File $tool @args 2>&1 | ForEach-Object { "$_" }) -join "`n"; $LASTEXITCODE -eq 0 }
function Result($name, $good) { if ($good) { $script:pass++; "  ok    $name" } else { $script:fail++; "  FAIL  $name"; ($script:out -split "`n" | Select-Object -First 8) -replace '^', '        ' } }
function Check($name) { Result $name (Run @args) }
function Refuse($name) { Result $name (-not (Run @args)) }
function Says($name, $want) { [void](Run @args); Result $name ($script:out -match "(?m)$want") }
function Wait-File($f) { foreach ($i in 1..80) { if (Test-Path -LiteralPath $f) { return $true }; Start-Sleep -Milliseconds 100 }; $false }
function Lnk($n) { (New-Object -ComObject WScript.Shell).CreateShortcut("$T\menu\Claude $n.lnk") }
function Setup { $ErrorActionPreference = 'Continue'; $script:out = (& cmd /c "$root\packaging\windows\claude-multi-desktop-setup.cmd" 2>&1 | ForEach-Object { "$_" }) -join "`n"; $LASTEXITCODE }
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')   # the setup file's install adds a throwaway folder to it

"claude-multi-desktop tests (Windows, $Shell)"
try {
  Says 'version prints' '^claude-multi-desktop \d' version
  Says 'help prints' 'side by side on Windows' help
  Refuse 'refuse an unknown command' frobnicate

  Check 'add Work' add Work
  Result 'the shortcut opens that account' ((Lnk 'Work').Arguments -like '*claude-multi-desktop.ps1" open "Work" --shortcut')
  Result 'it runs a copy that stays' (Test-Path "$U\.claude-multi-desktop\claude-multi-desktop.ps1")
  Result 'it has an icon' ((Get-Item "$U\.claude-multi-desktop\icons\Work.ico").Length -gt 1000)
  Check 'add a name with a space and a colour' add 'Client A' --color '#2E9D6A'
  Check 'add the default account' add Main --default
  Refuse 'refuse a duplicate name' add work
  Refuse 'refuse a second default account' add Main2 --default
  Refuse 'refuse a slash in the name' add 'a/b'
  Refuse 'refuse a quote in the name' add "a'b"
  Refuse 'refuse a name ending in 3p' add Team-3p
  Refuse 'refuse a bad colour' add Blue --color nothex
  [IO.File]::WriteAllText("$T\notes.txt", 'not a picture')
  Refuse 'refuse a file that is not a picture' add Nope --icon "$T\notes.txt"
  Check 'add with a picture' add Picture --icon "$root\site\assets\social.png"
  Refuse 'refuse a colour for a picture' icon Picture --color 7A5AE0
  Check 'icon --color' icon Work --color 7A5AE0
  Check 'rename' rename Picture 'Photo Lab'
  Result 'the old shortcut is gone, the new one is there' (-not (Test-Path "$T\menu\Claude Picture.lnk") -and (Test-Path "$T\menu\Claude Photo Lab.lnk"))
  Says 'a renamed account keeps its folder' 'Claude Photo Lab +- +.*Claude-Picture$' list
  Check 'remove' remove 'Photo Lab'
  Result 'its shortcut and icon are gone' (-not (Test-Path "$T\menu\Claude Photo Lab.lnk") -and -not (Test-Path "$U\.claude-multi-desktop\icons\Photo Lab.ico"))
  Says 'list --names' '^Client A$' list --names

  Check 'open Work' open Work
  Result 'Claude started' (Wait-File "$D\Claude-Work\started-with")
  Check 'add an account whose name begins another''s' add Client
  $s = Lnk 'Client A'; Start-Process $s.TargetPath -ArgumentList $s.Arguments -WindowStyle Hidden
  Result 'the shortcut of Client A starts it' (Wait-File "$D\Claude-Client A\started-with")
  $s = Lnk 'Client'; $env:CLAUDE_APP = "$T\gone.exe"; $p = Start-Process $s.TargetPath -ArgumentList $s.Arguments -WindowStyle Hidden -PassThru; $env:CLAUDE_APP = "$T\app\claude.exe"
  foreach ($i in 1..100) { $p.Refresh(); if ($p.HasExited -or $p.MainWindowTitle -eq 'claude-multi-desktop') { break }; Start-Sleep -Milliseconds 100 }
  $script:out = "exited: $($p.HasExited), window: $($p.MainWindowTitle)"; Result 'a shortcut that cannot open Claude says so in a window' ($p.MainWindowTitle -eq 'claude-multi-desktop')
  if (-not $p.HasExited) { $p.Kill() }
  Check 'open the default account' open Main
  Result 'it started without a folder of its own' (Wait-File "$D\claude_pzs8sxrjxfjjc\started-with")
  Says 'list shows Work open' '^Claude Work +open' list
  Says 'and Client A' '^Claude Client A +open' list
  Says 'and the default account' '^Claude Main +open' list
  Says 'but not Client' '^Claude Client +- ' list
  $moved = "$U\AppData\Local\Packages\Claude_pzs8sxrjxfjjc\LocalCache\Local\Claude-Data\Claude-Client"; New-Item -ItemType Directory $moved, "$D\Claude-Client" | Out-Null; [IO.File]::WriteAllText("$moved\Local State", '{}')
  Says 'data that Windows 10 keeps in the package is found' '^Claude Client +- +~.*LocalCache.*Claude-Client$' list
  $ms = [long]([DateTime]::UtcNow - [DateTime]'1970-01-01').TotalMilliseconds
  [IO.File]::WriteAllText("$D\Claude-Work\plan-usage-history.json", "{""samples"":[{""t"":$ms,""u"":{""fh"":12.4,""sd"":57}}]}")
  Says 'status shows recorded usage' '^Claude Work +open +12% +57% ' status
  Refuse 'refuse to delete an account that is open' remove 'Client A' --delete-data --yes
  Refuse 'refuse to separate an account that is open' separate Work
  Check 'quit Work' quit Work
  Says 'Work is closed' '^Claude Work +- ' list
  Says 'Client A is still open' '^Claude Client A +open' list
  Check 'quit --all' quit --all
  Says 'everything is closed' 'No Claude window was open' quit --all
  [IO.File]::WriteAllText("$U\stubborn", ''); [void](Run open Work); Start-Sleep 2; $env:CMD_QUIT_WAIT = '1'
  Refuse 'quit says so when Claude does not close' quit Work
  Remove-Item "$U\stubborn"; $env:CMD_QUIT_WAIT = $null
  Check 'and quits it once it can' quit Work

  $C = "$U\.claude"; $P = "$C\projects\C--site"
  New-Item -ItemType Directory "$C\skills\deploy", "$P\memory", "$P\11111111-aaaa", "$C\scheduled-tasks\daily", "$C\plugins", "$D\Claude-Work\claude-code-sessions\a\b" | Out-Null
  $files = @{ "$C\CLAUDE.md" = 'be brief'; "$C\skills\deploy\SKILL.md" = 'skill'; "$P\memory\MEMORY.md" = 'fact'; "$C\settings.json" = '{}'
    "$P\11111111-aaaa.jsonl" = 'mine'; "$P\11111111-aaaa\sub.jsonl" = 'sub'; "$P\22222222-bbbb.jsonl" = 'theirs'; "$C\scheduled-tasks\daily\SKILL.md" = 'task'
    "$C\plugins\known.json" = '{"path":"' + "$C\plugins\x".Replace('\', '\\') + '"}'
    "$D\Claude-Work\claude-code-sessions\a\b\local_1.json" = '{"cliSessionId": "11111111-aaaa"}'
    "$D\Claude-Work\claude-code-sessions\a\b\scheduled-tasks.json" = '{"tasks":[{"file":"C:\\Users\\you\\.claude\\scheduled-tasks\\daily\\SKILL.md"}]}'
    "$U\.claude.json" = '{"token":"secret","projects":{"C:/Site":1,"c:/site":2},"mcpServers":{"files":{"command":"npx","args":["-y","a&b"]}}}' }
  foreach ($f in $files.Keys) { [IO.File]::WriteAllText($f, $files[$f]) }
  Says 'separate Work' 'Sessions +1 of its own copied' separate Work
  $S = "$U\.claude-work"
  Result 'it has a copy of the setup' ((Get-Content "$S\CLAUDE.md", "$S\skills\deploy\SKILL.md", "$S\projects\C--site\memory\MEMORY.md") -join ' ' -eq 'be brief skill fact')
  Result 'it has its own session, with what belongs to it' ((Test-Path "$S\projects\C--site\11111111-aaaa.jsonl") -and (Test-Path "$S\projects\C--site\11111111-aaaa\sub.jsonl"))
  Result 'it has its own scheduled task' (Test-Path "$S\scheduled-tasks\daily\SKILL.md")
  Result 'it does not have another account''s session' (-not (Test-Path "$S\projects\C--site\22222222-bbbb.jsonl"))
  $j = Get-Content "$S\.claude.json" -Raw
  Result 'MCP servers were copied, sign-in details were not' (($j | ConvertFrom-Json).mcpServers.files.args[1] -eq 'a&b' -and $j -notmatch 'secret')
  Result 'plugin paths point at the copy' ((Get-Content "$S\plugins\known.json" -Raw | ConvertFrom-Json).path -eq "$S\plugins\x")
  Remove-Item "$D\Claude-Work\started-with"; Check 'open the separate account' open Work
  Result 'it started with its own Claude Code folder' ((Wait-File "$D\Claude-Work\started-with") -and $(Start-Sleep -Milliseconds 300; Get-Content "$D\Claude-Work\started-with") -eq $S)
  Remove-Item "$D\Claude-Client A\started-with"; $env:CLAUDE_CONFIG_DIR = $S; Check 'open a shared account from a separate one''s session' open 'Client A'; $env:CLAUDE_CONFIG_DIR = $null
  Result 'it started with the shared one' ((Wait-File "$D\Claude-Client A\started-with") -and $(Start-Sleep -Milliseconds 300; Get-Content "$D\Claude-Client A\started-with") -eq 'shared')
  New-Item -ItemType Directory "$S\sessions" | Out-Null
  [IO.File]::WriteAllText("$S\sessions\$PID.json", '{"hostSessionId":"local_1111","status":"busy","name":"plan trip"}')
  [IO.File]::WriteAllText("$D\Claude-Work\claude-code-sessions\a\b\local_1111.json", '{"sessionId":"local_1111"}')
  Says 'peers names the account and the session' '^Work +busy +plan trip  \(separate\)$' peers
  Check 'quit both' quit Work 'Client A'
  [IO.File]::WriteAllText("$S\projects\C--site\33333333-cccc.jsonl", 'newer'); [IO.File]::WriteAllText("$D\Claude-Work\claude-code-sessions\a\b\local_3.json", '{"cliSessionId":"33333333-cccc"}')
  Says 'share Work again' 'uses ~\\\.claude again' share Work
  Result 'a session it had made came along' (Test-Path "$P\33333333-cccc.jsonl")
  Refuse 'the default account cannot be separate' separate Main

  Check 'doctor finds nothing wrong' doctor
  Remove-Item "$T\menu\Claude Work.lnk"
  Refuse 'doctor finds a missing shortcut' doctor
  Check 'doctor --fix makes it again' doctor --fix
  Result 'it is there' (Test-Path "$T\menu\Claude Work.lnk")
  Refuse 'bar is for macOS' bar
  Check 'remove --delete-data' remove Work --delete-data --yes
  Result 'its folders are gone' (-not (Test-Path "$D\Claude-Work") -and -not (Test-Path $S))
  Refuse 'refuse to delete the default account''s data' remove Main --delete-data --yes

  # The file behind the Download button: it installs the command, adds an account and opens it.
  if ($Shell -eq 'powershell') {
    $env:CMD_SETUP_SOURCE = $tool; $env:CMD_SETUP_NAME = 'Setup Test'
    Result 'the setup file finishes' ((Setup) -eq 0 -and $script:out -match 'Claude Setup Test is in the Start menu')
    Result 'it installed the command' (Test-Path "$U\.claude-multi-desktop\claude-multi-desktop.cmd")
    Result 'it made the shortcut' (Test-Path "$T\menu\Claude Setup Test.lnk")
    Result 'it opened the account' (Wait-File "$D\Claude-Setup Test\started-with")
    Check 'quit it' quit 'Setup Test'
    $env:CMD_SETUP_NO_OPEN = '1'
    Result 'run again, it keeps the account it made' ((Setup) -eq 0)
    $env:CMD_SETUP_NAME = 'a/b'
    Result 'it fails on a name the tool refuses' ((Setup) -eq 1)
    $env:CMD_SETUP_SOURCE = "$T\missing.ps1"
    Result 'it fails when it cannot get the script' ((Setup) -eq 1)
    $env:CMD_SETUP_SOURCE = $null; $env:CMD_SETUP_NAME = $null; $env:CMD_SETUP_NO_OPEN = $null
  }
} finally {
  if ([Environment]::GetEnvironmentVariable('Path', 'User') -ne $userPath) { [Environment]::SetEnvironmentVariable('Path', $userPath, 'User') }
  Get-Process claude -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq "$T\app\claude.exe" } | Stop-Process -Force
}
''; "$script:pass passed, $script:fail failed"
Start-Sleep 1; Remove-Item -LiteralPath $T -Recurse -Force -ErrorAction SilentlyContinue
exit [int]($script:fail -gt 0)
