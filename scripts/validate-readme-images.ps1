<#
.SYNOPSIS
    Verify every image referenced by README.md exists and is a valid PNG.

.DESCRIPTION
    Parses README.md for Markdown image references ![alt](path) and HTML <img>
    tags, then checks each LOCAL path: the file must exist, be non-empty, and
    start with the PNG magic signature. Remote (http) images are skipped.
    Exits non-zero if any referenced image is missing or invalid, so CI fails.
#>
[CmdletBinding()]
param(
    [string]$Readme = (Join-Path (Split-Path -Parent $PSScriptRoot) "README.md")
)

$ErrorActionPreference = "Stop"
if (-not (Test-Path $Readme)) { throw "README not found: $Readme" }
$root = Split-Path -Parent $Readme
$text = Get-Content -Raw -LiteralPath $Readme

$paths = New-Object System.Collections.Generic.List[string]
foreach ($m in [regex]::Matches($text, '!\[[^\]]*\]\(([^)\s]+)')) { $paths.Add($m.Groups[1].Value) }
foreach ($m in [regex]::Matches($text, '<img[^>]*\ssrc\s*=\s*["'']([^"'']+)["'']')) { $paths.Add($m.Groups[1].Value) }

$pngSig = [byte[]](0x89, 0x50, 0x4E, 0x47)
$checked = 0; $bad = 0
foreach ($p in ($paths | Select-Object -Unique)) {
    if ($p -match '^(https?:)?//') { Write-Host "  skip (remote): $p"; continue }
    $checked++
    $full = Join-Path $root $p   # forward slashes resolve on Windows + Linux
    if (-not (Test-Path $full)) { Write-Warning "  MISSING: $p"; $bad++; continue }
    $len = (Get-Item $full).Length
    if ($len -le 0) { Write-Warning "  EMPTY: $p"; $bad++; continue }
    if ($p -match '\.png$') {
        $head = [System.IO.File]::ReadAllBytes($full)[0..3]
        if (@(Compare-Object $head $pngSig -SyncWindow 0).Count -ne 0) {
            Write-Warning "  NOT A VALID PNG: $p"; $bad++; continue
        }
    }
    Write-Host ("  OK  {0,-34} {1,8:N0} bytes" -f $p, $len)
}

if ($checked -eq 0) { Write-Warning "No local image references found in README."; }
if ($bad -gt 0) { throw "$bad referenced image(s) missing or invalid." }
Write-Host "All $checked referenced image(s) present and valid."
