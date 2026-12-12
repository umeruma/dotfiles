#Requires -Version 5.1
# Windows counterpart of install-apps.zsh:
# 1) mise [bootstrap.packages] via winget, and ShareX with uploads disabled
# 2) Cursor CLI + herdr + Cua Driver via official installers (not on winget)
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
