// ============================================================================
// configs.scad  --  Central catalogue of common size configurations.
//
// All known device and power-supply dimensions live here as named presets so
// you only edit ONE place. params.scad picks a preset by name; you can still
// override any individual dimension there.
//
// Each PC preset is  [ thickness_w, height_h, depth_d ]  (mm).
// Each PSU preset is [ length_l,   width_w,  thickness_t ] (mm).
// Add a new model by appending a [name, [dims]] row to the lists below.
// ============================================================================

// ---- PC CHASSIS PRESETS ----------------------------------------------------
// The classic ThinkCentre "Tiny" chassis (M83 / M92p / M93p and siblings) all
// share the same 34.5 x 179 x 182.9 mm shell. Later Gen-2 "Tiny" (M710q etc.)
// are essentially the same footprint; "Nano" (M90n) is much smaller.
pc_presets = [
    ["M93p_Tiny", [34.5, 179.0, 182.9]],   // also M92p, M83, M73, M53 Tiny
    ["M92p_Tiny", [34.5, 179.0, 182.9]],
    ["M83_Tiny",  [34.5, 179.0, 182.9]],
    ["Gen2_Tiny", [34.5, 179.0, 183.0]],    // M710q / M720q / M910q / M920q
    ["M90n_Nano", [22.0, 179.0,  88.0]],    // ThinkCentre Nano (much smaller)
    ["Custom",    [34.5, 179.0, 182.9]],    // edit overrides in params.scad
];

// ---- POWER SUPPLY (ADAPTER BRICK) PRESETS ----------------------------------
// Slim-tip Lenovo bricks. Measure yours and tweak if needed; nominal values:
psu_presets = [
    ["Slim65W",  [108.0, 46.0, 26.0]],   // 20V 3.25A ThinkCentre Tiny 65W
    ["Slim90W",  [130.0, 58.0, 30.0]],   // 20V 4.5A  90W
    ["Slim135W", [145.0, 72.0, 25.0]],   // 20V 6.75A 135W (M-series w/ dGPU)
    ["Custom",   [108.0, 46.0, 26.0]],   // edit overrides in params.scad
];

// ---- LOOKUP HELPERS --------------------------------------------------------
// Return the [dims] vector for a named preset, or undef if not found.
function preset_dims(table, name) =
    let (hits = [for (row = table) if (row[0] == name) row[1]])
    len(hits) > 0 ? hits[0] : undef;

function pc_dims(name)  = preset_dims(pc_presets, name);
function psu_dims(name) = preset_dims(psu_presets, name);
