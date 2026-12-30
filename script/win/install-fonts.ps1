#Requires -Version 5.1
# Download fonts used by Windows Terminal and Rex into the per-user Fonts folder.
# Windows counterpart of mise/macos/fonts.toml.
# Skips a font that is already there; set MORALERSPACE_TAG / UDEV_GOTHIC_TAG to install that release over it.
# - Moralerspace Neon (Windows Terminal) — https://github.com/yuru7/moralerspace (SIL OFL)
# - UDEV Gothic (Rex) — https://github.com/yuru7/udev-gothic (SIL OFL)
$ErrorActionPreference = 'Stop'

. "$PSScriptRoot/_lib.ps1"

Add-Type -AssemblyName System.Drawing

$fontsDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
$regPath = 'HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'
New-Item -ItemType Directory -Force -Path $fontsDir | Out-Null
if (-not (Test-Path -LiteralPath $regPath)) {
  New-Item -Path $regPath -Force | Out-Null
}

function Install-UserFontFile {
  param([Parameter(Mandatory)][string]$SourcePath)

  $name = [System.IO.Path]::GetFileName($SourcePath)
  $dest = Join-Path $fontsDir $name
  try {
    Copy-Item -LiteralPath $SourcePath -Destination $dest -Force
  } catch {
    if (Test-Path -LiteralPath $dest) {
      Write-Host "  skip $name (already installed / in use by another process)"
      return
    }
    throw
  }

  $collection = New-Object System.Drawing.Text.PrivateFontCollection
  try {
    $collection.AddFontFile($dest)
    $family = $collection.Families[0].Name
  } finally {
    $collection.Dispose()
  }

  # Style from filename (MoralerspaceNeon-Bold.ttf → Bold).
  $stem = [System.IO.Path]::GetFileNameWithoutExtension($name)
  $style = if ($stem -match '-(Regular|Bold|Italic|BoldItalic)$') { $Matches[1] } else { 'Regular' }
  $regName = "$family $style (TrueType)"
  New-ItemProperty -Path $regPath -Name $regName -Value $dest -PropertyType String -Force | Out-Null
  Write-Host "  installed $dest ($family $style)"
}

function Install-GitHubFont {
  param(
    [Parameter(Mandatory)][string]$Repo,
    [Parameter(Mandatory)][string]$ZipPrefix,
    [Parameter(Mandatory)][string]$Filter,
    [string]$Tag
  )

  if (-not $Tag) {
    if (Test-Path (Join-Path $fontsDir $Filter)) {
      Write-Host "$Filter already installed."
      return
    }
    $Tag = (Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest").tag_name
  }
  if (-not $Tag) {
    throw "Could not resolve $Repo release tag"
  }

  $id = [guid]::NewGuid().ToString('N')
  $zipPath = Join-Path ([System.IO.Path]::GetTempPath()) "font-$id.zip"
  $work = Join-Path ([System.IO.Path]::GetTempPath()) "font-$id"
  New-Item -ItemType Directory -Force -Path $work | Out-Null

  Write-Host "→ $Filter ($Repo $Tag)"
  try {
    Invoke-WebRequest -Uri "https://github.com/$Repo/releases/download/$Tag/$ZipPrefix$Tag.zip" -OutFile $zipPath -UseBasicParsing
    Expand-Archive -LiteralPath $zipPath -DestinationPath $work -Force
    $faces = Get-ChildItem -Path $work -Recurse -Filter $Filter
    if (-not $faces) {
      throw "No $Filter found in $Repo $Tag zip"
    }
    foreach ($face in $faces) {
      Install-UserFontFile -SourcePath $face.FullName
    }
  } finally {
    Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
    Remove-Item -Force $zipPath -ErrorAction SilentlyContinue
  }
}

Install-GitHubFont -Repo 'yuru7/moralerspace' -ZipPrefix 'Moralerspace_' -Filter 'MoralerspaceNeon-*.ttf' -Tag $env:MORALERSPACE_TAG
# The hyphen keeps out UDEVGothic35-* and UDEVGothicJPDOC-* (see mise/macos/fonts.toml)
Install-GitHubFont -Repo 'yuru7/udev-gothic' -ZipPrefix 'UDEVGothic_' -Filter 'UDEVGothic-*.ttf' -Tag $env:UDEV_GOTHIC_TAG
