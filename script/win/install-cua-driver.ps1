#Requires -Version 5.1
# Install Cua Driver via the official Windows installer and register its MCP
# server with Claude Code and Cursor (macOS: nix/home-manager/tools/apps/cua-driver.nix):
#   https://cua.ai/cua-driver
#   irm https://cua.ai/driver/install.ps1 | iex
#
# Idempotent: skips the install when cua-driver.exe exists, and only adds
# MCP entries and the telemetry opt-out when they are missing.
$ErrorActionPreference = 'Stop'

. "$PSScriptRoot/_lib.ps1"

$bin = Join-Path $env:LOCALAPPDATA 'Programs\Cua\cua-driver\bin\cua-driver.exe'

if (Test-Path $bin) {
  Write-Host 'Cua Driver already installed.'
} else {
  Write-Host 'Installing Cua Driver (official: irm https://cua.ai/driver/install.ps1 | iex)...'
  # `cua-driver connect` would install its skill into ~/.agents, which links to this repo
  $env:CUA_DRIVER_NO_CONNECT = '1'
  Invoke-RestMethod -Uri 'https://cua.ai/driver/install.ps1' | Invoke-Expression
  if (-not (Test-Path $bin)) {
    throw "Cua Driver install finished but $bin was not found."
  }
}

if (-not ((& $bin telemetry status) -match '^Telemetry: disabled')) {
  & $bin telemetry disable | Out-Null
}

if (Test-CommandAvailable claude) {
  & claude mcp get cua-driver *> $null
  if ($LASTEXITCODE -ne 0) {
    & claude mcp add -s user cua-driver -- $bin mcp
  }
}

$cursorMcp = Join-Path $HOME '.cursor\mcp.json'
$config = if (Test-Path $cursorMcp) { Get-Content $cursorMcp -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
if (-not $config.PSObject.Properties['mcpServers']) {
  $config | Add-Member -NotePropertyName mcpServers -NotePropertyValue ([pscustomobject]@{})
}
if (-not $config.mcpServers.PSObject.Properties['cua-driver']) {
  $config.mcpServers | Add-Member -NotePropertyName 'cua-driver' -NotePropertyValue ([pscustomobject]@{ command = $bin; args = @('mcp') })
  New-Item -ItemType Directory -Force -Path (Split-Path $cursorMcp) | Out-Null
  $config | ConvertTo-Json -Depth 10 | Set-Content -Path $cursorMcp -Encoding utf8
}

Write-Host 'Cua Driver ready. Restart Claude Code / Cursor to load the cua-driver MCP server.'
