#Requires -Version 5.1
# Keep apps that do not need to stay resident from starting at sign-in,
# disabled like Task Manager's Startup apps tab. Re-enable there or in the app.
$ErrorActionPreference = 'Stop'

# StartupApproved value: first byte 3 = disabled (2 = enabled), then a FILETIME
$disabled = [byte[]](3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)

$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
if (-not (Test-Path $run)) { New-Item -Path $run -Force | Out-Null }
foreach ($name in 'Steam', 'electron.app.Notion', 'Teams', 'Figma Agent') {
  Set-ItemProperty -Path $run -Name $name -Value $disabled -Type Binary
}

# MSIX apps start via their package StartupTask. State 1 = disabled by user,
# which the app cannot turn back on.
$appData = 'HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\CurrentVersion\AppModel\SystemAppData'
foreach ($task in 'MSTeams_8wekyb3d8bbwe\TeamsTfwStartupTask', 'Microsoft.MicrosoftOfficeHub_8wekyb3d8bbwe\WebViewHostStartupId') {
  $key = Join-Path $appData $task
  if (Test-Path $key) { Set-ItemProperty -Path $key -Name State -Value 1 -Type DWord }
}
