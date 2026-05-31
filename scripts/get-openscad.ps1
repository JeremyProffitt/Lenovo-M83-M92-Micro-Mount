<#
.SYNOPSIS
    Resolve a usable OpenSCAD executable, downloading a portable copy on demand.

.DESCRIPTION
    Resolution order:
      1. tools/openscad/**/openscad.exe   (portable copy in this repo)
      2. C:\Program Files\OpenSCAD\openscad.exe
      3. `openscad` on PATH
      4. Download the portable OpenSCAD 2021.01 zip, extract into tools/openscad,
         and use that.

    The portable binary lives under tools/openscad/ which is .gitignored, so the
    executable is never committed.

    Prints status to the host and writes ONLY the resolved path to the output
    stream, so callers can do:  $scad = & scripts/get-openscad.ps1
#>
[CmdletBinding()]
param(
    # Pin the portable version used when downloading.
    [string]$Version = "2021.01"
)

$ErrorActionPreference = "Stop"
$repo  = Split-Path -Parent $PSScriptRoot
$tools = Join-Path $repo "tools\openscad"

function Test-Scad([string]$exe) {
    if (-not $exe) { return $false }
    if (-not (Test-Path $exe)) { return $false }
    try { & $exe --version *> $null; return $true } catch { return $false }
}

# On Windows, openscad.exe is a GUI-subsystem app: PowerShell's call operator
# does NOT wait for it and never sets $LASTEXITCODE. The sibling openscad.com is
# the console wrapper that blocks and returns an exit code - prefer it.
function Use-Console([string]$exe) {
    $com = [System.IO.Path]::ChangeExtension($exe, ".com")
    if (Test-Path $com) { return $com }
    return $exe
}

# 1. Portable copy already extracted in the repo.
$portable = Get-ChildItem -Path $tools -Filter openscad.exe -Recurse -ErrorAction SilentlyContinue |
            Select-Object -First 1
if ($portable -and (Test-Scad $portable.FullName)) {
    Write-Host "Using portable OpenSCAD: $($portable.FullName)"
    return (Use-Console $portable.FullName)
}

# 2. Standard install location.
$installed = "C:\Program Files\OpenSCAD\openscad.exe"
if (Test-Scad $installed) {
    Write-Host "Using installed OpenSCAD: $installed"
    return (Use-Console $installed)
}

# 3. On PATH.
$cmd = Get-Command openscad -ErrorAction SilentlyContinue
if ($cmd -and (Test-Scad $cmd.Source)) {
    Write-Host "Using OpenSCAD from PATH: $($cmd.Source)"
    return (Use-Console $cmd.Source)
}

# 4. Download the portable build on demand.
Write-Host "OpenSCAD not found - downloading portable $Version ..."
New-Item -ItemType Directory -Force -Path $tools | Out-Null
$zip   = Join-Path $tools "OpenSCAD-$Version-x86-64.zip"
$urls  = @(
    "https://files.openscad.org/OpenSCAD-$Version-x86-64.zip",
    "https://sourceforge.net/projects/openscad.mirror/files/openscad-$Version/OpenSCAD-$Version-x86-64.zip/download"
)
$ok = $false
foreach ($u in $urls) {
    try {
        Write-Host "  downloading $u"
        Invoke-WebRequest -Uri $u -OutFile $zip -UseBasicParsing
        $ok = $true; break
    } catch {
        Write-Warning "  failed: $($_.Exception.Message)"
    }
}
if (-not $ok) { throw "Could not download portable OpenSCAD from any mirror." }

Write-Host "  extracting ..."
Expand-Archive -Path $zip -DestinationPath $tools -Force
Remove-Item $zip -Force

$portable = Get-ChildItem -Path $tools -Filter openscad.exe -Recurse -ErrorAction SilentlyContinue |
            Select-Object -First 1
if (-not ($portable -and (Test-Scad $portable.FullName))) {
    throw "Portable OpenSCAD extracted but openscad.exe was not runnable."
}
Write-Host "Portable OpenSCAD ready: $($portable.FullName)"
return (Use-Console $portable.FullName)
