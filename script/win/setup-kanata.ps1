#Requires -Version 5.1
# Register a logon task that runs kanata elevated, so it also sees keys in
# admin (UAC) windows and a Win key held there is never left stuck.
# Prerequisites:
#   - kanata installed:  mise run install-apps   (jtroo.kanata_gui)
#   - config linked:     mise dotfiles apply     (home-win/Documents/kanata/kanata.kbd)
# Needs admin; relaunches itself elevated.
$ErrorActionPreference = 'Stop'

. "$PSScriptRoot/_lib.ps1"

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
  [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
  $p = Start-Process pwsh -Verb RunAs -Wait -PassThru -ArgumentList @('-NoProfile', '-File', "`"$PSCommandPath`"")
  exit $p.ExitCode
}

# winget installs the portable zip and registers this exe as a command alias
# (a symlink under WinGet\Links), which stays stable across version upgrades.
$exeName = 'kanata_windows_gui_winIOv2_x64.exe'
$exePath = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Links\$exeName"

if (-not (Test-Path $exePath)) {
  throw @"
kanata was not found at:
  $exePath
Install it first:  mise run install-apps   (or: winget install jtroo.kanata_gui)
"@
}

$cfg = Join-Path $HOME 'Documents\kanata\kanata.kbd'
if (-not (Test-Path $cfg)) {
  throw "kanata config not found: $cfg  (run: mise dotfiles apply)"
}

$user = [Security.Principal.WindowsIdentity]::GetCurrent().Name
$action = New-ScheduledTaskAction -Execute $exePath -Argument "--cfg `"$cfg`"" -WorkingDirectory (Split-Path $cfg)
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $user
$principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit 0 -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
Register-ScheduledTask -TaskName 'Kanata' -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force | Out-Null

$oldShortcut = Join-Path ([Environment]::GetFolderPath('Startup')) 'Kanata.lnk'
if (Test-Path $oldShortcut) { Remove-Item $oldShortcut }

Get-Process ($exeName -replace '\.exe$') -ErrorAction SilentlyContinue | Stop-Process -Force
Start-ScheduledTask -TaskName 'Kanata'

Write-Host "==> Registered logon task 'Kanata' (elevated): $exePath --cfg $cfg"
