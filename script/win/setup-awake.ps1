#Requires -Version 5.1
# Keep this PC reachable for agents (Rex, Cua Driver) while plugged in:
# never sleep or hibernate, turn the display off after 15 minutes without
# locking, and turn off the screen saver lock and Dynamic Lock. Cua Driver
# cannot send input to a locked session. Sign-in at boot stays as it is.
# Needs admin for CONSOLELOCK; relaunches itself elevated.
$ErrorActionPreference = 'Stop'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
  [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
  $p = Start-Process pwsh -Verb RunAs -Wait -PassThru -ArgumentList @('-NoProfile', '-File', "`"$PSCommandPath`"")
  exit $p.ExitCode
}

powercfg /change standby-timeout-ac 0
powercfg /change hibernate-timeout-ac 0
powercfg /change monitor-timeout-ac 15
# "If you've been away, when should Windows require you to sign in again?" = Never
powercfg /setacvalueindex SCHEME_CURRENT SUB_NONE CONSOLELOCK 0
powercfg /setactive SCHEME_CURRENT

$desktop = 'HKCU:\Control Panel\Desktop'
Set-ItemProperty -Path $desktop -Name ScreenSaveActive -Value '0'
Set-ItemProperty -Path $desktop -Name ScreenSaverIsSecure -Value '0'

$winlogon = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Winlogon'
Set-ItemProperty -Path $winlogon -Name EnableGoodbye -Value 0 -Type DWord

powercfg /query SCHEME_CURRENT SUB_SLEEP STANDBYIDLE | Select-String 'Current AC'
powercfg /query SCHEME_CURRENT SUB_NONE CONSOLELOCK | Select-String 'Current AC'
