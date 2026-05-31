// ============================================================================
// lib/psu_holder.scad  --  Open cradle for the power brick.
//
// The brick lies with its largest face toward the wall (projects ~psu_t off
// the wall). Footprint: X = psu_l, Z = psu_w. Held by a bottom shelf, two end
// walls, a front lip, and two strap slots for a velcro / zip-tie strap.
// Back/Y=0 face is the wall side. `with_back` adds a self-contained back wall.
// ============================================================================

include <util.scad>

function psu_eff_l() = psu_l + 2 * psu_clearance;   // along wall (X)
function psu_eff_d() = psu_t + 2 * psu_clearance;   // off wall  (Y)
function psu_eff_h() = psu_w + 2 * psu_clearance;   // up wall   (Z)

function psu_holder_footprint() =
    [psu_eff_l() + 2 * wall_thick, psu_eff_h() + wall_thick];

module psu_cradle(with_back = true) {
    ww = psu_eff_l(); dd = psu_eff_d(); hh = psu_eff_h();
    bt = with_back ? wall_thick : 0;
    union() {
        if (with_back)
            cube([ww + 2 * wall_thick, wall_thick, hh + wall_thick]);
        // bottom shelf with two strap slots
        difference() {
            translate([0, bt, 0])
                cube([ww + 2 * wall_thick, dd, wall_thick]);
            for (x = [ (ww + 2*wall_thick) * 0.25, (ww + 2*wall_thick) * 0.75 ])
                translate([x - strap_slot_w/2, bt + dd/2, 0])
                    strap_slot(strap_slot_w, strap_slot_len * 0.6, wall_thick + 1);
        }
        // two end walls
        for (x = [0, ww + wall_thick])
            translate([x, bt, 0]) cube([wall_thick, dd, hh]);
        // front retaining lip
        translate([0, bt + dd - wall_thick, 0])
            cube([ww + 2 * wall_thick, wall_thick, hh * 0.6]);
    }
}
