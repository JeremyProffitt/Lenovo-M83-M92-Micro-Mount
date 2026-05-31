// ============================================================================
// lib/pc_holder.scad  --  Three selectable ways to hold the Lenovo Tiny.
//
// Every holder is modelled with its wall/back face at Y=0, growing +Y off the
// wall, footprint in X (width) and Z (height). pc_holder() dispatches on the
// global `pc_mount_style`. `with_back` adds a self-contained back wall (used by
// the modular layout); the integrated layout passes false and lets the main
// backplate be the back.
//
// Orientation in all styles: the PC's large faces are parallel to the wall so
// the part only projects ~pc_w (34.5 mm) off the wall. A vent window is cut in
// the back so the wall-facing face can breathe.
// ============================================================================

include <util.scad>

// Effective (clearance-added) PC dimensions.
function pc_eff_w() = pc_d + 2 * pc_clearance;   // along wall (X)
function pc_eff_d() = pc_w + 2 * pc_clearance;   // off wall  (Y)
function pc_eff_h() = pc_h + 2 * pc_clearance;   // full PC height (Z)
// Actual height of supporting structure (capped so the part fits the bed).
function pc_sup_h()  = min(pc_eff_h(), pc_support_h);

// The X by Z footprint a holder occupies (for layout math).
function pc_holder_footprint() =
    [pc_eff_w() + 2 * wall_thick, pc_sup_h()];

// Vent window cut through a back wall of thickness `bt`, centred on the
// holder's back, sized to most of the PC face.
module pc_vent_window(bt) {
    if (pc_vent_openings) {
        ww = pc_eff_w(); hh = pc_eff_h();
        translate([wall_thick + ww / 2, -0.1, pc_eff_h() / 2 + wall_thick])
            rotate([-90, 0, 0])
                rbox([ww * 0.7, hh * 0.6, bt + 0.2],
                     min(ww, hh) * 0.15);
}}

// ---- "vertical": open-top cradle; PC drops in, rests on a bottom shelf,
//      hugged by two end walls and a front retaining lip. ---------------------
module pc_holder_vertical(with_back = true) {
    ww = pc_eff_w(); dd = pc_eff_d(); hh = pc_sup_h();
    bt = wall_thick;
    union() {
        // optional back wall (+ vent window)
        if (with_back)
            difference() {
                cube([ww + 2 * wall_thick, bt, hh + wall_thick]);
                pc_vent_window(bt);
            }
        // bottom shelf
        translate([0, with_back ? bt : 0, 0])
            cube([ww + 2 * wall_thick, dd, wall_thick]);
        // two end walls (hug the depth ends of the PC)
        for (x = [0, ww + wall_thick])
            translate([x, with_back ? bt : 0, 0])
                cube([wall_thick, dd, hh]);
        // front retaining lip (lower portion only; open top to slide PC in)
        translate([0, (with_back ? bt : 0) + dd - wall_thick, 0])
            cube([ww + 2 * wall_thick, wall_thick, lip_height]);
    }
}

// ---- "flat": full back panel behind the PC's large face, retained by a
//      perimeter lip with an open slot at top to slide the PC in. -------------
module pc_holder_flat(with_back = true) {
    ww = pc_eff_w(); dd = pc_eff_d(); hh = pc_sup_h();
    bt = with_back ? wall_thick : 0;
    union() {
        if (with_back)
            difference() {
                cube([ww + 2 * wall_thick, wall_thick, hh + 2 * wall_thick]);
                pc_vent_window(wall_thick);
            }
        // perimeter lips: bottom, two sides, and short top catches
        translate([0, bt, 0])
            cube([ww + 2 * wall_thick, dd, wall_thick]);                 // bottom
        for (x = [0, ww + wall_thick])
            translate([x, bt, 0])
                cube([wall_thick, dd, hh + wall_thick]);                 // sides
        // top catches (two short tabs leaving a central opening)
        for (x = [0, ww * 0.7 + wall_thick])
            translate([x, bt, hh + wall_thick])
                cube([ww * 0.3 + wall_thick, dd, wall_thick]);
        // front retaining lip across the bottom
        translate([0, bt + dd - wall_thick, 0])
            cube([ww + 2 * wall_thick, wall_thick, lip_height]);
    }
}

// ---- "strapped": flat pad with strap slots; PC held by velcro / zip ties. ---
module pc_holder_strapped(with_back = true) {
    ww = pc_eff_w(); hh = pc_sup_h();
    pad_w = ww + 2 * wall_thick;
    pad_h = hh + 2 * wall_thick;
    pt = max(wall_thick, 4);    // pad needs body for the strap slots
    difference() {
        union() {
            cube([pad_w, pt, pad_h]);
            // small foot ridge so the PC rests on something at the bottom
            translate([0, pt, 0]) cube([pad_w, 10, wall_thick]);
        }
        // two pairs of strap slots (upper and lower), running across X
        for (z = [pad_h * 0.28, pad_h * 0.72])
            for (s = [0, 1])
                translate([pad_w * (0.18 + 0.5 * s), pt / 2, z])
                    rotate([90, 0, 0])
                        strap_slot(strap_slot_w, strap_slot_len, pt + 1);
    }
}

// ---- Dispatcher ------------------------------------------------------------
module pc_holder(with_back = true) {
    if (pc_mount_style == "vertical")      pc_holder_vertical(with_back);
    else if (pc_mount_style == "flat")     pc_holder_flat(with_back);
    else if (pc_mount_style == "strapped") pc_holder_strapped(with_back);
    else assert(false, str("Unknown pc_mount_style: ", pc_mount_style));
}
