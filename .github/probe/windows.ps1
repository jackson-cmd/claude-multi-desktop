# What Claude Desktop does on Windows with one data folder per account. Prints facts; it never signs in.
param([string]$Out = 'probe-out')
$ErrorActionPreference = 'Continue'
New-Item -ItemType Directory -Force $Out | Out-Null
$pkg = Get-AppxPackage -Name 'Claude*'
$pkg | Format-List Name, PackageFamilyName, Version, Architecture, SignatureKind, InstallLocation
$exe = Get-ChildItem $pkg.InstallLocation -Recurse -Filter 'claude.exe' -ErrorAction SilentlyContinue | Select-Object -First 5 -ExpandProperty FullName
"exe: $($exe -join ' | ')"
$exe = @($exe)[0]
"== manifest"; Select-String -Path (Join-Path $pkg.InstallLocation 'AppxManifest.xml') -Pattern 'Application Id|Executable|Virtualization|Protocol|StartupTask|Capability' | ForEach-Object { $_.Line.Trim() }
function Mains { Get-CimInstance Win32_Process -Filter "Name='claude.exe'" | Where-Object { $_.CommandLine -notmatch '--type=' } }
Start-Process $exe
Start-Process $exe -ArgumentList "--user-data-dir=`"$env:APPDATA\Claude-Work`""
$env:CLAUDE_CONFIG_DIR = "$env:USERPROFILE\.claude-personal"
Start-Process $exe -ArgumentList "--user-data-dir=`"$env:APPDATA\Claude-Client A`""
Remove-Item Env:CLAUDE_CONFIG_DIR
Start-Sleep 30
"== main processes"; Mains | ForEach-Object { "$($_.ProcessId) $($_.CommandLine)" }
"== CLAUDE_CONFIG_DIR"
python -m pip install -q psutil 2>&1 | Out-Null
Mains | ForEach-Object { python -c "import psutil,sys; print(sys.argv[1], psutil.Process(int(sys.argv[1])).environ().get('CLAUDE_CONFIG_DIR'))" $_.ProcessId }
"== windows"; Get-Process claude -ErrorAction SilentlyContinue | Where-Object MainWindowHandle -ne 0 | ForEach-Object { "$($_.Id) [$($_.MainWindowTitle)]" }
"== folders"
Get-ChildItem $env:APPDATA, $env:LOCALAPPDATA, $env:USERPROFILE -Force -Directory -Filter '*claude*' | ForEach-Object FullName
Get-ChildItem "$env:LOCALAPPDATA\Packages\$($pkg.PackageFamilyName)\LocalCache" -Recurse -Depth 2 -Directory -ErrorAction SilentlyContinue | Select-Object -First 30 | ForEach-Object FullName
"-- Work"; Get-ChildItem "$env:APPDATA\Claude-Work" -Force -ErrorAction SilentlyContinue | ForEach-Object Name
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$b = [Windows.Forms.SystemInformation]::VirtualScreen
$bmp = New-Object Drawing.Bitmap $b.Width, $b.Height
[Drawing.Graphics]::FromImage($bmp).CopyFromScreen($b.Location, [Drawing.Point]::Empty, $b.Size)
$bmp.Save((Join-Path (Resolve-Path $Out) 'three.png'))
"== the same account again"; $n = @(Mains).Count
Start-Process $exe -ArgumentList "--user-data-dir=`"$env:APPDATA\Claude-Work`""; Start-Sleep 8; "main processes before $n after $(@(Mains).Count)"
"== asking Work to close"
$w = Mains | Where-Object CommandLine -match 'Claude-Work' | Select-Object -First 1
taskkill /PID $w.ProcessId
$t = 0; while ((Get-Process -Id $w.ProcessId -ErrorAction SilentlyContinue) -and $t -lt 12) { Start-Sleep 1; $t++ }
"after $t s, still there: $([bool](Get-Process -Id $w.ProcessId -ErrorAction SilentlyContinue))"
"== left"; Mains | ForEach-Object { "$($_.ProcessId) $($_.CommandLine)" }
