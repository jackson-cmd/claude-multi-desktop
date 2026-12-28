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
"== seen from outside: $(Test-Path "$env:APPDATA\Claude-Work") $(Test-Path "$env:APPDATA\Claude")"
$real = "$env:LOCALAPPDATA\Packages\$($pkg.PackageFamilyName)\LocalCache\Roaming"
foreach ($d in "$real\Claude", "$real\Claude-Work", "$env:LOCALAPPDATA\Claude-Data", "$env:LOCALAPPDATA\Claude") { "-- $d"; (Get-ChildItem $d -Force -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name) -join ' ' }
"-- Work"; Get-ChildItem "$env:APPDATA\Claude-Work" -Force -ErrorAction SilentlyContinue | ForEach-Object Name
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$b = [Windows.Forms.SystemInformation]::VirtualScreen
$bmp = New-Object Drawing.Bitmap $b.Width, $b.Height
[Drawing.Graphics]::FromImage($bmp).CopyFromScreen($b.Location, [Drawing.Point]::Empty, $b.Size)
$bmp.Save((Join-Path (Resolve-Path $Out) 'three.png'))
"== Claude-Data"; Get-Content "$env:LOCALAPPDATA\Claude-Data\README.txt"; Get-ChildItem "$env:LOCALAPPDATA\Claude-Data" -Recurse -Depth 1 -Force | Select-Object -First 12 -ExpandProperty FullName
"== where Cowork's service looks"
$svc = [IO.File]::ReadAllBytes((Join-Path $pkg.InstallLocation 'app\resources\cowork-svc.exe'))
foreach ($enc in [Text.Encoding]::ASCII, [Text.Encoding]::Unicode) { $t = $enc.GetString($svc)
  [regex]::Matches($t, '[ -~]{0,70}(Claude-Data|vm_bundles|AppData|rootfs\.vhdx|LocalCache|user-data-dir|not under|outside)[ -~]{0,90}') | Select-Object -First 25 | ForEach-Object { $_.Value.Trim() } }
"== an account outside AppData"
Start-Process $exe -ArgumentList "--user-data-dir=`"$env:USERPROFILE\Claude Accounts\Claude-Out`""; Start-Sleep 12
"seen from outside: $(Test-Path "$env:USERPROFILE\Claude Accounts\Claude-Out\Local State")"
Start-Process $exe -ArgumentList "--user-data-dir=`"$env:LOCALAPPDATA\Claude-Data\Claude-In`""; Start-Sleep 12
"seen from outside: $(Test-Path "$env:LOCALAPPDATA\Claude-Data\Claude-In\Local State")"
Mains | ForEach-Object { "$($_.ProcessId) $($_.CommandLine)" }
