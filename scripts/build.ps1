<#
.SYNOPSIS
    Render all STL files (dist/stl) and preview images (docs/img) for the mount.

.DESCRIPTION
    Resolves OpenSCAD via get-openscad.ps1 (downloading a portable copy if
    needed), renders the print-ready STLs and the README preview PNGs, validates
    that every image referenced by README.md exists, and (by default) opens the
    image folder for review.

.EXAMPLE
    pwsh scripts/build.ps1
    pwsh scripts/build.ps1 -NoOpen      # don't pop open the folder
#>
[CmdletBinding()]
param(
    [switch]$NoOpen,
    [switch]$SkipImages,
    [switch]$SkipStl
)

$ErrorActionPreference = "Stop"
$repo   = Split-Path -Parent $PSScriptRoot
$stlDir = Join-Path $repo "dist\stl"
$imgDir = Join-Path $repo "docs\img"
New-Item -ItemType Directory -Force -Path $stlDir, $imgDir | Out-Null

$scad = & (Join-Path $PSScriptRoot "get-openscad.ps1")
Write-Host "OpenSCAD: $scad"
Write-Host ((& $scad --version) 2>&1)

# name | source file | -D definitions (without orient_for_print)
$targets = @(
    @{ name = "integrated-vertical"; file = "mount_integrated.scad"; defs = @('pc_mount_style="vertical"',  'show="mount"') }
    @{ name = "integrated-flat";     file = "mount_integrated.scad"; defs = @('pc_mount_style="flat"',      'show="mount"') }
    @{ name = "integrated-strapped"; file = "mount_integrated.scad"; defs = @('pc_mount_style="strapped"',  'show="mount"') }
    @{ name = "wall-cleat";          file = "mount_integrated.scad"; defs = @('show="wall_cleat"') }
    @{ name = "modular-pc-vertical"; file = "mount_modular.scad";    defs = @('part="pc"', 'pc_mount_style="vertical"') }
    @{ name = "modular-psu";         file = "mount_modular.scad";    defs = @('part="psu"') }
    @{ name = "modular-clip";        file = "mount_modular.scad";    defs = @('part="clip"') }
    @{ name = "modular-cleat";       file = "mount_modular.scad";    defs = @('part="cleat"') }
)

# Preview images (assembly orientation) keyed by README references.
$images = @(
    @{ name = "integrated-vertical"; file = "mount_integrated.scad"; defs = @('pc_mount_style="vertical"', 'show="all"') }
    @{ name = "integrated-flat";     file = "mount_integrated.scad"; defs = @('pc_mount_style="flat"',     'show="all"') }
    @{ name = "integrated-strapped"; file = "mount_integrated.scad"; defs = @('pc_mount_style="strapped"', 'show="all"') }
    @{ name = "modular";             file = "mount_modular.scad";    defs = @('part="all"', 'pc_mount_style="vertical"') }
    @{ name = "wall-cleat";          file = "mount_integrated.scad"; defs = @('show="wall_cleat"') }
)

# Turn def strings like  pc_mount_style="vertical"  into -D args with the inner
# quotes escaped (\") so Windows PowerShell passes them through to OpenSCAD
# instead of stripping them.
function Def-Args([string[]]$defs) {
    $r = @()
    foreach ($d in $defs) { $r += @('-D', ($d -replace '"', '\"')) }
    return $r
}

function Invoke-Scad([string[]]$scadArgs) {
    # Redirect each stream to a FILE (not 2>&1) so the native exit code survives
    # in Windows PowerShell 5.1.
    $eo = [System.IO.Path]::GetTempFileName()
    $ee = [System.IO.Path]::GetTempFileName()
    try {
        & $scad @scadArgs 1> $eo 2> $ee
        $code = $LASTEXITCODE
        if ($code -ne 0) {
            $log = (Get-Content -Raw -LiteralPath $eo -ErrorAction SilentlyContinue) +
                   (Get-Content -Raw -LiteralPath $ee -ErrorAction SilentlyContinue)
            if ($log) { Write-Host $log }
            throw "OpenSCAD failed (exit $code): $($scadArgs -join ' ')"
        }
    } finally {
        Remove-Item $eo, $ee -Force -ErrorAction SilentlyContinue
    }
}

if (-not $SkipStl) {
    Write-Host "`n=== STL ==="
    foreach ($t in $targets) {
        $o = Join-Path $stlDir "$($t.name).stl"
        $a = @('-o', $o) + (Def-Args $t.defs) +
             @('-D', 'orient_for_print=true', (Join-Path $repo $t.file))
        Invoke-Scad $a
        Write-Host ("  {0,-22} {1,8:N0} bytes" -f $t.name, (Get-Item $o).Length)
    }
}

if (-not $SkipImages) {
    Write-Host "`n=== Images ==="
    foreach ($t in $images) {
        $o = Join-Path $imgDir "$($t.name).png"
        $a = @('-o', $o, '--imgsize=1280,960', '--colorscheme=Tomorrow',
               '--viewall', '--autocenter', '--render') + (Def-Args $t.defs) +
             @('-D', 'orient_for_print=false', (Join-Path $repo $t.file))
        Invoke-Scad $a
        Write-Host ("  {0,-22} {1,8:N0} bytes" -f $t.name, (Get-Item $o).Length)
    }
}

# Validate README image references.
Write-Host "`n=== Validate README images ==="
& (Join-Path $PSScriptRoot "validate-readme-images.ps1")

if (-not $NoOpen -and -not $SkipImages) {
    Write-Host "`nOpening $imgDir for review ..."
    Invoke-Item $imgDir
}

Write-Host "`nDone. STLs in dist/stl, images in docs/img."
