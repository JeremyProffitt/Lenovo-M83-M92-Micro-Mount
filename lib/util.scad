// ============================================================================
// lib/util.scad  --  Small reusable geometry helpers.
// ============================================================================

// A box with rounded vertical edges (rounded in X/Y, straight in Z).
// size = [x, y, z]; r = corner radius.
module rbox(size, r = 2) {
    rr = min(r, size[0] / 2, size[1] / 2);
    hull() {
        for (x = [rr, size[0] - rr], y = [rr, size[1] - rr])
            translate([x, y, 0]) cylinder(r = rr, h = size[2]);
    }
}

// A flat wall plate: back face at Y=0, spanning X=[0,w], Z=[0,h], thickness th
// in +Y. Corners rounded by r. This is the canonical "against the wall" plate.
module wall_plate(w, h, th, r = 3) {
    translate([0, th, 0]) rotate([90, 0, 0]) rbox([w, h, th], r);
}

// Countersunk screw hole, drilled along -Z into a part (head opens upward at z=0).
// Place it where you want the head to sit, pointing the bit downward.
module countersink(shank_d, head_d, depth, head_h = 3) {
    eps = 0.05;
    translate([0, 0, -depth]) cylinder(d = shank_d, h = depth + eps);
    translate([0, 0, -head_h]) cylinder(d1 = shank_d, d2 = head_d, h = head_h + eps);
    translate([0, 0, -eps]) cylinder(d = head_d, h = head_h);   // clearance above head
}

// A slot (rounded rectangle hole) for velcro straps / zip ties.
// Oriented in X/Y, extruded through Z by `thru`.
module strap_slot(slot_w, slot_len, thru) {
    eps = 0.05;
    translate([0, 0, -eps])
        hull() for (x = [slot_w / 2, slot_len - slot_w / 2])
            translate([x, 0, 0]) cylinder(d = slot_w, h = thru + 2 * eps);
}
