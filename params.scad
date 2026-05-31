// ============================================================================
// params.scad  --  All tunable parameters for the Lenovo Tiny wall mount.
//
// COORDINATE CONVENTION (assembly view):
//   X = width   (left-right, along the wall)
//   Y = depth   (away from the wall; wall surface is at Y = 0, parts grow +Y)
//   Z = height  (up the wall)
//
// Parts are modelled in this "hanging on the wall" orientation because it is
// the most intuitive. For printing, the assemblies rotate the body so the
// wall face lies flat on the bed (see `orient_for_print`). Your slicer can
// also auto-orient; the geometry is the same either way.
//
// Units: millimetres. Targets OpenSCAD 2021.01 (no newer-only builtins).
//
// Common size configurations live in configs.scad. Pick a model by name
// below; every individual dimension can still be overridden underneath.
// ============================================================================

include <configs.scad>

// ---- PRESET SELECTION ------------------------------------------------------
pc_model  = "M93p_Tiny";  // see pc_presets in configs.scad
psu_model = "Slim65W";    // see psu_presets in configs.scad

// ---- MODE SWITCHES ---------------------------------------------------------
// How the PC is held: "vertical" | "flat" | "strapped"
pc_mount_style = "vertical";
// Output layout: "integrated" (one backplate) | "modular" (separate parts)
layout = "integrated";
// What to render: "mount" | "wall_cleat" | "all" (mount + wall cleat staged)
show = "all";
// Rotate the result so the wall face is on the bed (Z=0), ready to slice.
orient_for_print = false;   // build.ps1 overrides this to true for STL export

// ---- LENOVO THINKCENTRE TINY CHASSIS (from configs.scad preset) ------------
// Defaults come from pc_dims(pc_model). To use your own numbers, set
// pc_model="Custom" and edit the Custom row in configs.scad, or replace the
// expressions below with literals.
pc_w = pc_dims(pc_model)[0];   // thickness of the PC (the narrow dimension)
pc_h = pc_dims(pc_model)[1];   // height
pc_d = pc_dims(pc_model)[2];   // depth (front-to-back of the PC)
pc_clearance = 1.5;   // gap added around the PC so it slides in/out easily

// Height of the holder that supports the PC. Capped below full PC height so the
// integrated backplate fits the H2D bed; the PC's top simply protrudes from the
// cradle (gravity / straps still hold it securely). Raise for more coverage.
pc_support_h = 150;

// Side vents run along the two large faces; keep them open in every style.
pc_vent_openings = true;

// ---- POWER SUPPLY (from configs.scad preset; MEASURE & ADJUST) ------------
psu_l = psu_dims(psu_model)[0];  // longest dimension of the brick
psu_w = psu_dims(psu_model)[1];  // width
psu_t = psu_dims(psu_model)[2];  // thickness
psu_clearance = 1.5;

// ---- FRENCH CLEAT ----------------------------------------------------------
cleat_angle     = 45;    // degrees; 45 is standard
cleat_thick     = 7;     // board thickness of the cleat (Y, off the wall)
cleat_height    = 45;    // vertical engagement height (Z) of the ramp
cleat_clearance = 0.4;   // gap between mount cleat and wall cleat (print fit)
cleat_screw_d   = 4.5;   // wood-screw shank clearance hole
cleat_screw_head_d = 9;  // countersink head diameter
cleat_screw_inset  = 16; // screw centre inset from each end of the wall cleat

// ---- STRUCTURE -------------------------------------------------------------
backplate_thick = 5;     // thickness of the main backplate (Y)
wall_thick      = 3.2;   // thickness of cradle / holder walls
lip_height      = 18;    // height of retaining lips / front catch
fillet_r        = 3;     // rounding radius on the backplate corners
strap_slot_w    = 4;     // width of velcro / zip-tie strap slots
strap_slot_len  = 26;    // length of strap slots

// ---- CABLE MANAGEMENT ------------------------------------------------------
cable_comb_fingers = 4;     // number of snap fingers in the comb
cable_comb_gap     = 9;     // opening width of each finger slot
cable_comb_depth   = 16;    // how far the comb projects (Y)
cable_clip_dia     = 12;    // nominal cable bundle diameter for standalone clip

// ---- LAYOUT SPACING --------------------------------------------------------
part_gap = 12;   // spacing between parts in the modular layout

// ---- PRINTER LIMIT (Bambu Lab H2D, single-nozzle usable area) --------------
// 325 (X) x 320 (Y) x 325 (Z) mm. Keep every printed part inside this.
h2d_x = 325;
h2d_y = 320;
h2d_z = 325;

// ---- RENDER QUALITY --------------------------------------------------------
$fn = 48;
