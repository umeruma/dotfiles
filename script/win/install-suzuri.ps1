#Requires -Version 5.1
# Install Suzuri (https://suzuri.ai) from its GitHub release (not on winget).
# The release .exe is an unsigned Inno Setup installer.
# Idempotent: skips when an uninstall entry named Suzuri exists.
$ErrorActionPreference = 'Stop'

$uninstallKeys = @(
  'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
  'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
)

function Test-SuzuriPresent {
  $null -ne (Get-ItemProperty $uninstallKeys -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -like 'Suzuri*' })
}

if (Test-SuzuriPresent) {
  Write-Host 'Suzuri already installed.'
  exit 0
}

$url = 'https://github.com/harrywang/suzuri/releases/latest/download/suzuri-windows-x86_64.exe'
$installer = Join-Path ([System.IO.Path]::GetTempPath()) 'suzuri-windows-x86_64.exe'
Write-Host "Installing Suzuri ($url)..."
Invoke-WebRequest -Uri $url -OutFile $installer
try {
  $p = Start-Process -FilePath $installer -ArgumentList '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART' -Wait -PassThru
  if ($p.ExitCode -ne 0) { throw "Suzuri installer failed (exit $($p.ExitCode))" }
} finally {
  Remove-Item $installer -ErrorAction SilentlyContinue
}

if (-not (Test-SuzuriPresent)) {
  throw 'Suzuri install finished but no uninstall entry was found.'
}
Write-Host 'Suzuri ready.'
