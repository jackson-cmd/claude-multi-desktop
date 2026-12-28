# The whole round with the real Claude Desktop on Windows: three accounts open at once, one of them separate, then quit.
# It never signs in. For a machine you can throw away (CI runs it): it makes accounts in your user folder.
param([string]$Out = 'real-out')
$ErrorActionPreference = 'Continue'
if (-not $env:CI) { 'set CI=1 to run this; it makes and deletes accounts in your user folder'; exit 1 }
if ($PSVersionTable.PSVersion.Major -ge 7) { Import-Module Appx -UseWindowsPowerShell -WarningAction SilentlyContinue }
$tool = Join-Path (Split-Path $PSScriptRoot) 'claude-multi-desktop.ps1'
[void](New-Item -ItemType Directory -Force $Out); $script:fail = 0
function Tool { (powershell -NoProfile -ExecutionPolicy Bypass -File $tool @args 2>&1 | ForEach-Object { "$_" }) -join "`n" }
function Check($name, $good, $more) { if ($good) { "  ok    $name" } else { $script:fail = 1; "  FAIL  $name"; $more } }
function Until($test) { foreach ($i in 1..30) { if (& $test) { return $true }; Start-Sleep -Milliseconds 500 }; $false }
function State($n, $s) { (Tool list) -match "(?m)^Claude $n +$s " }
function Main($n) { Get-CimInstance Win32_Process -Filter "Name='claude.exe'" | Where-Object { $_.CommandLine -notmatch '--type=' -and $_.CommandLine -match $n } | Select-Object -First 1 }
function Code($n) { python (Join-Path $PSScriptRoot 'claude_env.py') (Main $n).ProcessId }

"Claude Desktop $((Get-AppxPackage -Name Claude).Version) on $((Get-CimInstance Win32_OperatingSystem).Caption)"
$t = (Tool add Main --default), (Tool add Work), (Tool add 'Client A' --color 2E9D6A) -join "`n"; $t
Check 'three accounts are in the Start menu' (@(Get-ChildItem ([Environment]::GetFolderPath('Programs')) -Filter 'Claude *.lnk').Count -eq 3) $t
$t = Tool separate 'Client A'; Check 'make Client A separate' ($t -match 'now has its own') $t
Invoke-Item (Join-Path ([Environment]::GetFolderPath('Programs')) 'Claude Work.lnk')
Invoke-Item (Join-Path ([Environment]::GetFolderPath('Programs')) 'Claude Client A.lnk')
$t = Tool open Main; $t
foreach ($n in 'Work', 'Client A', 'Main') { Check "$n is open" (Until { State $n open }) (Tool list) }
if ($script:fail) { 'Claude did not open, so the rest cannot be checked'; exit 1 }
Check 'each has a window' (Until { @(Get-Process claude | Where-Object MainWindowHandle -ne 0).Count -eq 3 }) (Get-Process claude | Format-Table Id, MainWindowHandle | Out-String)
Start-Sleep 6; $t = Tool status; $t; [IO.File]::WriteAllText((Join-Path (Resolve-Path $Out) 'status.txt'), $t)
$seven = (pwsh -NoProfile -File $tool status 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'PowerShell 7 says the same' ($seven -eq $t) $seven
function Folder($n) { if ((Tool list) -match "(?m)^Claude $n +\S+ +~(.*?)\s*$") { $env:USERPROFILE + $Matches[1] } }
foreach ($n in 'Work', 'Client A', 'Main') {
  Check "the data of $n is where the tool says" (Until { Test-Path "$(Folder $n)\Local State" }) "$(Folder $n)`n$((Get-ChildItem "$env:LOCALAPPDATA\Claude*", "$env:LOCALAPPDATA\Packages\Claude_*" -Recurse -Depth 5 -Filter 'Local State' -ErrorAction SilentlyContinue).FullName -join "`n")"
  "        $(Folder $n)"
}
Check 'Client A has its own Claude Code folder' ((Code 'Claude-Client A') -eq "$env:USERPROFILE\.claude-client-a") (Code 'Claude-Client A')
Check 'Work has the shared one' ((Code 'Claude-Work') -eq 'none') (Code 'Claude-Work')
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$b = [Windows.Forms.SystemInformation]::VirtualScreen; $bmp = New-Object Drawing.Bitmap $b.Width, $b.Height
[Drawing.Graphics]::FromImage($bmp).CopyFromScreen($b.Location, [Drawing.Point]::Empty, $b.Size); $bmp.Save((Join-Path (Resolve-Path $Out) 'three.png'))
$t = Tool quit Work; Check 'quit Work' ($t -match 'Quit +Claude Work') $t
Check 'Work is closed, Client A is still open' ((State Work '-') -and (State 'Client A' open)) (Tool list)
[void](Tool open Work); Check 'open Work again' (Until { State Work open }) (Tool list); Start-Sleep 4
$t = Tool quit --all; Check 'quit --all' (([regex]::Matches($t, '(?m)^Quit ')).Count -eq 3) $t
Check 'no window is left' (-not (Main '.')) (Tool list)
$t = Tool doctor; Check 'doctor' ($t -match 'No problems found') $t
Copy-Item "$env:USERPROFILE\.claude-multi-desktop\icons\*.ico" $Out
[void](Tool install); $env:Path = [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + $env:Path   # what a new terminal gets
$t = (claude-multi-desktop quit "Client A" 2>&1 | ForEach-Object { "$_" }) -join "`n"
Check 'after install, the command works in a new terminal' ($t -match 'Not open Claude Client A') $t
Start-Sleep 3; $dir = Folder Work; $t = Tool remove Work --delete-data --yes; Check 'remove with its data' ($dir -and -not (Test-Path $dir)) $t
exit $script:fail
