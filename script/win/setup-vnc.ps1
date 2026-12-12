#Requires -Version 5.1
# Run TightVNC Server as a service so macOS Screen Sharing (vnc://<host>:5900)
# can reach this PC over Tailscale, including the sign-in screen.
#   - installs GlavSoft.TightVNC if missing (also in [bootstrap.packages])
#   - starts the service at boot, turns off the HTTP viewer (port 5800)
#   - limits inbound TightVNC to Tailscale addresses (100.64.0.0/10)
#   - runs Tailscale unattended so the tailnet is up before sign-in
# Needs admin; relaunches itself elevated. The VNC password is set by hand in
# the config window this opens, never in the repo.
$ErrorActionPreference = 'Stop'

. "$PSScriptRoot/_lib.ps1"

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
  [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
  $p = Start-Process pwsh -Verb RunAs -Wait -PassThru -ArgumentList @('-NoProfile', '-File', "`"$PSCommandPath`"")
  exit $p.ExitCode
}

$exe = Join-Path $env:ProgramFiles 'TightVNC\tvnserver.exe'
if (-not (Test-Path $exe)) {
  winget install --id GlavSoft.TightVNC --exact --silent --accept-package-agreements --accept-source-agreements
  if (-not (Test-Path $exe)) { throw "TightVNC install finished but $exe was not found." }
}

if (-not (Get-Service tvnserver -ErrorAction SilentlyContinue)) {
  & $exe -install -silent
}
Set-Service tvnserver -StartupType Automatic

$reg = 'HKLM:\SOFTWARE\TightVNC\Server'
# New-Item -Force would wipe the key's values (and the password) when it exists
if (-not (Test-Path $reg)) { New-Item -Path $reg | Out-Null }
Set-ItemProperty -Path $reg -Name AcceptHttpConnections -Value 0 -Type DWord

$tailnet = '100.64.0.0/10'
Get-NetFirewallApplicationFilter -Program $exe -ErrorAction SilentlyContinue |
  Get-NetFirewallRule | Get-NetFirewallAddressFilter |
  Set-NetFirewallAddressFilter -RemoteAddress $tailnet
if (-not (Get-NetFirewallRule -DisplayName 'TightVNC (Tailscale)' -ErrorAction SilentlyContinue)) {
  New-NetFirewallRule -DisplayName 'TightVNC (Tailscale)' -Direction Inbound -Protocol TCP -LocalPort 5900 `
    -RemoteAddress $tailnet -Action Allow | Out-Null
}

$tailscale = Join-Path $env:ProgramFiles 'Tailscale\tailscale.exe'
if (Test-Path $tailscale) { & $tailscale set --unattended }

Restart-Service tvnserver

Write-Host 'TightVNC is running as a service. Set the "Primary password" in the window that opens, then Apply.'
& $exe -configservice
