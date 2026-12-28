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
"== the same account again"; $n = @(Mains).Count
Start-Process $exe -ArgumentList "--user-data-dir=`"$env:APPDATA\Claude-Work`""; Start-Sleep 8; "main processes before $n after $(@(Mains).Count)"
Add-Type @'
using System; using System.Collections.Generic; using System.Runtime.InteropServices;
public static class W {
  delegate bool P(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumWindows(P p, IntPtr l);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr h, System.Text.StringBuilder s, int n);
  [DllImport("user32.dll")] static extern IntPtr SendMessageTimeout(IntPtr h, uint m, IntPtr w, IntPtr l, uint f, uint t, out IntPtr r);
  public static List<string> End(uint pid) {
    var o = new List<string>();
    EnumWindows((h, l) => { uint q; GetWindowThreadProcessId(h, out q); if (q == pid) {
      var c = new System.Text.StringBuilder(200); GetClassName(h, c, 200); IntPtr r, r2;
      SendMessageTimeout(h, 0x11, IntPtr.Zero, (IntPtr)1, 2, 3000, out r); SendMessageTimeout(h, 0x16, (IntPtr)1, (IntPtr)1, 2, 3000, out r2);
      o.Add(c + " query=" + r); } return true; }, IntPtr.Zero);
    return o; } }
'@
function Gone($id, $secs) { $t = 0; while ((Get-Process -Id $id -ErrorAction SilentlyContinue) -and $t -lt $secs) { Start-Sleep 1; $t++ }; "after $t s, still there: $([bool](Get-Process -Id $id -ErrorAction SilentlyContinue))" }
"== end-of-session message to Work"
$w = Mains | Where-Object CommandLine -match 'Claude-Work' | Select-Object -First 1
[W]::End([uint32]$w.ProcessId); Gone $w.ProcessId 10
"== its helpers left: $(@(Get-CimInstance Win32_Process -Filter "Name='claude.exe'" | Where-Object CommandLine -match 'Claude-Work').Count)"
"== Work opens again"; Start-Process $exe -ArgumentList "--user-data-dir=`"$env:APPDATA\Claude-Work`""; Start-Sleep 8
"== left"; Mains | ForEach-Object { "$($_.ProcessId) $($_.CommandLine)" }
"== versions: $([Environment]::OSVersion.Version) ; Windows PowerShell $(powershell -NoProfile -Command '$PSVersionTable.PSVersion.ToString()')"
