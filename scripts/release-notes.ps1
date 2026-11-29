# HEXISO - Copyright (C) Nick Petropoulos (https://github.com/Altair47)
# SPDX-License-Identifier: AGPL-3.0-only
#
# Writes the GitHub release notes for a tag: that version's CHANGELOG.md section plus the zip's SHA-256.
# Usage:  powershell -ExecutionPolicy Bypass -File scripts\release-notes.ps1 -Tag v0.2.1 [-Out dist\notes.md]
# Fails (exit 1) if the tag does not match Cargo.toml, the section is missing, or the zip checksum is missing,
# so CI never publishes a release with the wrong version or empty notes.
param([Parameter(Mandatory)][string]$Tag, [string]$Out = "dist\notes.md")

$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$v = $Tag.TrimStart('v')
$cargo = (Select-String -Path Cargo.toml -Pattern '^version = "(.+)"' | Select-Object -First 1).Matches[0].Groups[1].Value
if ($cargo -ne $v) { Write-Host "Tag $Tag does not match Cargo.toml version $cargo. Bump Cargo.toml or fix the tag."; exit 1 }

$lines = Get-Content -Encoding utf8 CHANGELOG.md
$start = [array]::FindIndex([string[]]$lines, [Predicate[string]] { param($l) $l -match "^## $([regex]::Escape($v))(\s|$)" })
if ($start -lt 0) { Write-Host "CHANGELOG.md has no '## $v' section. Add one before tagging."; exit 1 }
$body = @()
for ($i = $start + 1; $i -lt $lines.Count -and $lines[$i] -notmatch '^## '; $i++) { $body += $lines[$i] }
if (-not ($body -join '').Trim()) { Write-Host "CHANGELOG.md section '## $v' is empty."; exit 1 }

$sumFile = "dist\hexiso-$v-win64.zip.sha256"
if (-not (Test-Path $sumFile)) { Write-Host "$sumFile not found. Run package.ps1 first."; exit 1 }
$sum = (Get-Content $sumFile -TotalCount 1).Trim()

$notes = ($body -join "`n").Trim() + "`n`n### SHA-256`n``$sum```n"
[IO.File]::WriteAllText($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out), $notes, (New-Object Text.UTF8Encoding $false))
# no BOM: Windows PowerShell's utf8 would prefix one and break the key name
if ($env:GITHUB_OUTPUT) { [IO.File]::AppendAllText($env:GITHUB_OUTPUT, "version=$v`n", (New-Object Text.UTF8Encoding $false)) }
Write-Host "Release notes for $Tag written to $Out"
