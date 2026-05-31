// ============================================================================
// mount_modular.scad  --  The mount as separate, independently-printable parts:
// PC holder, PSU cradle, cable clip(s), and the French wall cleat. Each holder
// is self-contained (own back wall) with two countersunk screw holes so it can
// be screwed straight to the wall or to a cleat.
//
// Select a single part for export, or tile them all for preview:
//   openscad -o pc.stl  -D 'part="pc"'  -D 'pc_mount_style="vertical"' mount_modular.scad
//   openscad -o all.png -D 'part="all"' mount_modular.scad
// ============================================================================

include <params.scad>
include <lib/util.scad>
include <lib/cleat.scad>
include <lib/pc_holder.scad>
include <lib/psu_holder.scad>
include <lib/cable.scad>

part = "all";    // "pc" | "psu" | "clip" | "cleat" | "all"

// Two countersunk screw holes through a self-contained back wall (drilled from
// the inside/front toward the wall) for a part whose footprint is [w, h].
module back_screws(fp) {
    w = fp[0]; h = fp[1];
    for (z = [h * 0.25, h * 0.75])
        translate([w / 2, wall_thick, z])
            rotate([-90, 0, 0])
                countersink(cleat_screw_d, cleat_screw_head_d, wall_thick + 1, 2.5);
}

module part_pc()  { difference() { pc_holder(true);  back_screws(pc_holder_footprint()); } }
module part_psu() { difference() { psu_cradle(true); back_screws(psu_holder_footprint()); } }
module part_clip(){ cable_clip(); }
module part_cleat(){
    french_cleat_wall(pc_holder_footprint()[0], cleat_thick, cleat_height,
                      cleat_screw_d, cleat_screw_head_d, cleat_screw_inset);
}

module to_print(h) {
    if (orient_for_print) translate([0, h, 0]) rotate([90, 0, 0]) children();
    else children();
}

if (part == "pc")         to_print(pc_holder_footprint()[1])  part_pc();
else if (part == "psu")   to_print(psu_holder_footprint()[1]) part_psu();
else if (part == "clip")  to_print(cable_clip_dia)            part_clip();
else if (part == "cleat") to_print(cleat_height)              part_cleat();
else {  // "all": tile parts along X for a preview render
    g = part_gap;
    x0 = 0;
    x1 = x0 + pc_holder_footprint()[0]  + g;
    x2 = x1 + psu_holder_footprint()[0] + g;
    x3 = x2 + (2 * (cable_clip_dia/2 + wall_thick)) + g;
    translate([x0, 0, 0]) part_pc();
    translate([x1, 0, 0]) part_psu();
    translate([x2, 0, 0]) part_clip();
    translate([x2, 0, 40]) part_clip();
    translate([x3, 0, 0]) part_cleat();
    echo(str("[size] modular parts are printed individually; widest = PC holder ",
             pc_holder_footprint()[0], " mm (H2D bed ", h2d_x, ")"));
}
