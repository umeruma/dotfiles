#Requires -Version 5.1
# Windows counterpart of install-apps.zsh:
# 1) mise [bootstrap.packages] via winget, and ShareX with uploads disabled
#    and macshot-like hotkeys (Win+Shift+3/4/5)
# 2) Cursor CLI + herdr + Cua Driver + Suzuri via official installers (not on winget)
$ErrorActionPreference = 'Stop'

. "$PSScriptRoot/_lib.ps1"

Assert-CommandAvailable mise

& mise bootstrap packages apply -y
if ($LASTEXITCODE -ne 0) {
  throw "mise bootstrap packages apply failed (exit $LASTEXITCODE)"
}

$sharex = 'HKCU:\SOFTWARE\ShareX'
if (-not (Test-Path $sharex)) { New-Item -Path $sharex | Out-Null }
Set-ItemProperty -Path $sharex -Name DisableUpload -Value 1 -Type DWord
# Explorer holds Win+Shift+3/4/5 (taskbar slots); free them for ShareX.
# Takes effect after Explorer restarts or the next sign-in.
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name DisabledHotkeys -Value '345' -Type String
# Copied, not linked: ShareX replaces this file on save, which would break a symlink.
# ShareX rewrites it from memory on exit, so quit ShareX before running this.
$sharexDir = Join-Path $HOME 'Documents\ShareX'
New-Item -ItemType Directory -Force $sharexDir | Out-Null
Copy-Item (Join-Path $PSScriptRoot '..\..\home-win\Documents\ShareX\HotkeysConfig.json') $sharexDir -Force

& "$PSScriptRoot/install-cursor-cli.ps1"
if ($LASTEXITCODE -ne 0) {
  throw "install-cursor-cli.ps1 failed (exit $LASTEXITCODE)"
}

& "$PSScriptRoot/install-herdr.ps1"
if ($LASTEXITCODE -ne 0) {
  throw "install-herdr.ps1 failed (exit $LASTEXITCODE)"
}

& "$PSScriptRoot/install-cua-driver.ps1"
if ($LASTEXITCODE -ne 0) {
  throw "install-cua-driver.ps1 failed (exit $LASTEXITCODE)"
}

& "$PSScriptRoot/install-suzuri.ps1"
if ($LASTEXITCODE -ne 0) {
  throw "install-suzuri.ps1 failed (exit $LASTEXITCODE)"
}
