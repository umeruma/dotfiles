#Requires -Version 5.1
# Keep apps that do not need to stay resident from starting at sign-in,
# disabled like Task Manager's Startup apps tab. Re-enable there or in the app.
$ErrorActionPreference = 'Stop'

# StartupApproved value: first byte 3 = disabled (2 = enabled), then a FILETIME
$disabled = [byte[]](3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)

$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
if (-not (Test-Path $run)) { New-Item -Path $run -Force | Out-Null }
foreach ($name in 'Steam', 'electron.app.Notion', 'Teams') {
  Set-ItemProperty -Path $run -Name $name -Value $disabled -Type Binary
}
