// ============================================================================
// mount_integrated.scad  --  One backplate carrying the PC holder, PSU cradle,
// cable comb and the French-cleat hook. Pair it with the wall cleat (printed
// from this same file with show="wall_cleat", or staged beside it via "all").
//
//   openscad -o out.stl -D 'pc_mount_style="vertical"' mount_integrated.scad
// ============================================================================

include <params.scad>
include <lib/util.scad>
include <lib/cleat.scad>
include <lib/pc_holder.scad>
include <lib/psu_holder.scad>
include <lib/cable.scad>

margin   = 8;
gap      = 12;        // vertical gap between PSU and PC
spacer_h = 32;        // bottom spacer pad height (keeps part plumb)
base_y   = cleat_standoff(cleat_thick);   // standoff off the wall

pc_fp  = pc_holder_footprint();
psu_fp = psu_holder_footprint();

plate_w = max(pc_fp[0], psu_fp[0], cable_comb_len()) + 2 * margin;

z_psu   = spacer_h + margin;
z_pc    = z_psu + psu_fp[1] + gap;
plate_h = z_pc + pc_fp[1] + cleat_height + margin;

pc_x    = (plate_w - pc_fp[0]) / 2;
psu_x   = (plate_w - psu_fp[0]) / 2;

// H2D single-nozzle fit check (laid flat: X by Z-as-Y on the bed).
echo(str("[size] integrated mount = ", plate_w, " x ", plate_h,
         " mm; H2D bed ", h2d_x, " x ", h2d_y));
assert(plate_w <= h2d_x && plate_h <= h2d_y,
       str("Integrated mount ", plate_w, " x ", plate_h,
           " exceeds H2D bed ", h2d_x, " x ", h2d_y,
           " - lower pc_support_h or use the modular layout."));

// ---- the device-side part (everything that hangs on the wall) --------------
module integrated_mount() {
    front_y = base_y + backplate_thick;
    union() {
        difference() {
            // backplate, standing off the wall by base_y
            translate([0, base_y, 0])
                wall_plate(plate_w, plate_h, backplate_thick, fillet_r);
            // vent window behind the PC (slot styles only)
            if (pc_vent_openings &&
                (pc_mount_style == "vertical" || pc_mount_style == "flat")) {
                ww = pc_eff_w(); hh = pc_sup_h();
                translate([pc_x + wall_thick + ww/2, base_y - 0.1,
                           z_pc + hh/2 + wall_thick])
                    rotate([-90, 0, 0])
                        rbox([ww*0.7, hh*0.6, backplate_thick + 0.2],
                             min(ww,hh)*0.15);
            }
        }
        // PC holder (backplate is its back -> with_back=false)
        translate([pc_x, front_y - wall_thick, z_pc]) pc_holder(false);
        // PSU cradle
        translate([psu_x, front_y - wall_thick, z_psu]) psu_cradle(false);
        // cable comb along the bottom margin
        translate([margin, front_y - wall_thick, 2])
            cable_comb(undef, spacer_h);
        // bottom spacer pad (sits against bare wall, Y[0, base_y])
        translate([margin, 0, 0])
            cube([plate_w - 2*margin, base_y, spacer_h]);
        // French-cleat hook at the top
        french_cleat_hook(plate_w, cleat_thick,
                          plate_h - margin, margin, cleat_clearance);
    }
}

// ---- the matching wall cleat (separate printed part) -----------------------
module wall_cleat_part() {
    french_cleat_wall(plate_w - 2*margin, cleat_thick, cleat_height,
                      cleat_screw_d, cleat_screw_head_d, cleat_screw_inset);
}

// ---- lay a Y=0-backed body flat on the bed for printing --------------------
module to_print(h) {
    if (orient_for_print) translate([0, h, 0]) rotate([90, 0, 0]) children();
    else children();
}

// ---- output ----------------------------------------------------------------
if (show == "mount")
    to_print(plate_h) integrated_mount();
else if (show == "wall_cleat")
    to_print(cleat_height) wall_cleat_part();
else {  // "all": mount, plus the wall cleat staged off to the side
    integrated_mount();
    translate([plate_w + 30, 0, 0]) wall_cleat_part();
}
