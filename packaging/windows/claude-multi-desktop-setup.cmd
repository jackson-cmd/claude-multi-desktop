@echo off
rem claude-multi-desktop for Windows 10 and 11. Double-click this file.
rem It installs the command claude-multi-desktop for your user (no administrator rights), asks for a name such as
rem Work, puts "Claude Work" in the Start menu and opens it, so that you can sign in there with your other account.
rem It downloads claude-multi-desktop.ps1 from the newest release and never modifies Claude.
rem https://github.com/jackson-cmd/claude-multi-desktop  -  MIT License  -  not affiliated with Anthropic
rem For tests: CMD_SETUP_SOURCE is a claude-multi-desktop.ps1 to use instead of the download, CMD_SETUP_NAME answers
rem the question and skips the pause at the end, CMD_SETUP_NO_OPEN leaves the new account closed.
setlocal
title claude-multi-desktop setup
set "CMD_PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "CMD_GOT=%TEMP%\claude-multi-desktop.ps1"
set "CMD_TOOL=%USERPROFILE%\.claude-multi-desktop\claude-multi-desktop.ps1"
set "CMD_URL=https://github.com/jackson-cmd/claude-multi-desktop/releases/latest/download/claude-multi-desktop.ps1"

echo Installing claude-multi-desktop ...
if defined CMD_SETUP_SOURCE goto :local
"%CMD_PS%" -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference = 'SilentlyContinue'; try { [Net.ServicePointManager]::SecurityProtocol = 'Tls12'; Invoke-WebRequest -UseBasicParsing $env:CMD_URL -OutFile $env:CMD_GOT } catch { [Console]::Error.WriteLine('The download failed: ' + $_.Exception.Message); exit 1 }"
if errorlevel 1 goto :failed
goto :install
:local
copy /y "%CMD_SETUP_SOURCE%" "%CMD_GOT%" >nul
if errorlevel 1 goto :failed

:install
"%CMD_PS%" -NoProfile -ExecutionPolicy Bypass -File "%CMD_GOT%" install >nul
if errorlevel 1 goto :failed
echo Installed. The command claude-multi-desktop works in every new terminal.
echo.
"%CMD_PS%" -NoProfile -ExecutionPolicy Bypass -Command "$n = $env:CMD_SETUP_NAME; if (-not $n) { $n = (Read-Host 'Name for the new account (press Enter for Work)').Trim() }; if (-not $n) { $n = 'Work' }; function Tool { & $env:CMD_PS -NoProfile -ExecutionPolicy Bypass -File $env:CMD_TOOL @args }; if (@(& $env:CMD_TOOL list --names) -notcontains $n) { Tool add $n; if ($LASTEXITCODE) { exit $LASTEXITCODE } }; if (-not $env:CMD_SETUP_NO_OPEN) { Tool open $n; if ($LASTEXITCODE) { exit $LASTEXITCODE } }; ''; ('Claude ' + $n + ' is in the Start menu. Sign in there with the email address of your other account:'); 'Claude emails a link. Open it on your phone and type the code it shows into that window.'; 'For another account, run this file again or type: claude-multi-desktop add NAME'"
if errorlevel 1 goto :failed
echo.
if not defined CMD_SETUP_NAME pause
exit /b 0

:failed
echo.
echo Setup did not finish. The message above says why. You need Claude Desktop from https://claude.ai/download
if not defined CMD_SETUP_NAME pause
exit /b 1
