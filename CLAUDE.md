# CLAUDE.md — project guide for Claude Code

Parametric OpenSCAD wall mount for a Lenovo ThinkCentre **Tiny** micro PC
(M83 / M92p / M93p), its power brick, and cable management. Prints on a
**Bambu Lab H2D**.

## Workflow rules

- **Always commit after key work is complete.** When a meaningful unit of work
  is done (a working module, a fixed bug, new tooling, docs), make a focused git
  commit with a clear message. Don't batch unrelated changes into one commit, and
  don't leave finished work uncommitted.
- Never commit the portable OpenSCAD binary or any `*.stl` build output (see
  `.gitignore`). **Do** commit `docs/img/*.png` (the README depends on them).
- Target **OpenSCAD 2021.01** language features only (the installed and the
  portable pinned version). Avoid newer-only builtins (`roof`, `textmetrics`, etc.).

## Printer limit — Bambu Lab H2D (max XYZ)

| Mode | X × Y × Z (mm) |
|---|---|
| Total build volume | 350 × 320 × 325 |
| **Single nozzle (design target)** | **325 × 320 × 325** |
| Dual nozzle | 300 × 320 × 325 |

Keep **every printed part within 325 × 320 (XY) × 325 (Z)**. `mount_integrated.scad`
contains an `assert` that fails the render if the backplate exceeds the bed.

## Key dimensions

| Item | mm | Notes |
|---|---|---|
| Lenovo Tiny chassis (W×H×D) | 34.5 × 179 × 182.9 | M83/M92p/M93p share this shell; ~1.3 kg |
| 65 W slim-tip adapter | ~108 × 46 × 26 | nominal — confirm by measuring |

All sizes live centrally in `configs.scad` (named presets) and `params.scad`.

## OpenSCAD — installed + portable on demand

- Installed on this machine: `C:\Program Files\OpenSCAD\openscad.exe` (v2021.01).
- A **portable** build can be installed on demand automatically. `scripts/get-openscad.ps1`
  resolves OpenSCAD in this order:
  1. `tools/openscad/**/openscad.exe` (portable copy in the repo)
  2. `C:\Program Files\OpenSCAD\openscad.exe`
  3. `openscad` on `PATH`
  4. **Download** `OpenSCAD-2021.01-x86-64.zip` from `https://files.openscad.org`
     (SourceForge mirror as fallback) and extract into `tools/openscad/`.
- `tools/openscad/` and `*.zip` are **gitignored** — the portable executable is
  downloaded on demand and **never committed**.

```powershell
$scad = & scripts/get-openscad.ps1   # prints status; returns the exe path
& $scad --version
```

## Build

```powershell
pwsh scripts/build.ps1            # all STLs -> dist/stl, images -> docs/img, validate, open folder
pwsh scripts/build.ps1 -NoOpen    # same, without opening the folder
pwsh scripts/validate-readme-images.ps1   # check README images exist & are valid PNGs
```

Single render:

```powershell
& $scad -o out.stl -D 'pc_mount_style="vertical"' -D 'show="mount"' -D orient_for_print=true mount_integrated.scad
```

## Layout / parameters

- `configs.scad` — central catalogue: `pc_presets`, `psu_presets`, lookup helpers.
- `params.scad` — preset selection + all tunables + mode switches
  (`pc_mount_style`, `layout`, `show`, `orient_for_print`, `pc_support_h`).
- `lib/` — `util`, `cleat`, `pc_holder` (vertical/flat/strapped), `psu_holder`, `cable`.
- `mount_integrated.scad` — one backplate; `show="mount"|"wall_cleat"|"all"`.
- `mount_modular.scad` — separate parts; `part="pc"|"psu"|"clip"|"cleat"|"all"`.

Coordinate convention (assembly view): X = width along wall, Y = depth off wall
(wall at Y=0), Z = up. `orient_for_print=true` rotates a part so its wall face
lies on the bed for slicing.

## CI

`.github/workflows/build.yml` installs OpenSCAD, renders all STLs + images, runs
`validate-readme-images.ps1`, and uploads `dist/stl` + `docs/img` as artifacts.
