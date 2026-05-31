// ============================================================================
// lib/cable.scad  --  Cable management: a snap-finger comb and a standalone clip.
//
// comb: a bar projecting +Y off the wall with open-top slots; press cables down
// between the fingers. clip: a C-ring on a small base, for the modular layout.
// Both modelled with their wall/back face at Y=0.
// ============================================================================

include <util.scad>

function cable_comb_len() =
    cable_comb_fingers * cable_comb_gap
    + (cable_comb_fingers + 1) * wall_thick;

// Snap-finger comb: a spine with rectangular fingers projecting off the wall;
// cables drop into the open-top slots between fingers. Each finger tip has a
// small retaining nub so cables don't pop out.
module cable_comb(len = undef, height = 26) {
    L = is_undef(len) ? cable_comb_len() : len;
    union() {
        // spine against the backplate
        cube([L, wall_thick, height]);
        // fingers, each with a tip nub that overhangs the slot for retention
        for (i = [0 : cable_comb_fingers])
            translate([i * (cable_comb_gap + wall_thick), 0, 0]) {
                cube([wall_thick, cable_comb_depth, height]);
                // nub overhangs +X into the slot by ~40% of the gap
                translate([wall_thick, cable_comb_depth - wall_thick, height - wall_thick])
                    cube([cable_comb_gap * 0.4, wall_thick, wall_thick]);
            }
    }
}

// A C-clip ring for a cable bundle, on a flat base (back face at Y=0).
module cable_clip(dia = undef) {
    d  = is_undef(dia) ? cable_clip_dia : dia;
    ro = d / 2 + wall_thick;
    union() {
        // base pad
        cube([2 * ro, wall_thick, 2 * ro]);
        // ring with a mouth opening facing +Z
        translate([ro, wall_thick, ro])
            rotate([-90, 0, 0])
                linear_extrude(height = max(d, 12))
                    difference() {
                        circle(r = ro);
                        circle(r = d / 2);
                        // mouth: a gap narrower than the cable so it snaps
                        polygon([[0,0],
                                 [ d*0.30, ro*1.5],
                                 [-d*0.30, ro*1.5]]);
                    }
    }
}
