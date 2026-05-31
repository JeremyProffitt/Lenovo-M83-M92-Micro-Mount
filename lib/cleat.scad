// ============================================================================
// lib/cleat.scad  --  French cleat: a male wall strip + a hook feature for the
// device backplate. Standoff (gap from wall to backplate) equals cleat_thick,
// so a bottom spacer keeps the hung part plumb.
//
// Cross-sections are drawn in the (Y,Z) plane (Y = off-wall depth, Z = up) and
// extruded along X (width) via extrudeYZ().
// ============================================================================

include <util.scad>

// Extrude a 2D (Y,Z) profile along X for `width`.
module extrudeYZ(width) {
    rotate([90, 0, 90]) linear_extrude(height = width) children();
}

// ---- Male wall cleat: screwed to the wall, ramp faces up & toward the room.
// Profile thick at the wall (Y=0, full height) tapering to the room side.
//   width      : X extent
//   t          : board thickness (off-wall depth)
//   h          : strip height (Z)
//   screw_d    : shank clearance
//   head_d     : countersink head dia
//   inset      : screw inset from each end
module french_cleat_wall(width, t, h, screw_d, head_d, inset) {
    difference() {
        extrudeYZ(width)
            polygon([[0, 0], [t, 0], [t, h - t], [0, h]]);
        // Countersunk screw holes, drilled from the room side (+Y) toward wall.
        for (x = [inset, width - inset])
            translate([x, t, h / 2])
                rotate([-90, 0, 0])         // point the bit along -Y
                    countersink(screw_d, head_d, t + 1, 3);
    }
}

// ---- Hook feature for the device backplate (UNION with backplate).
// Sits over the wall cleat's top ramp. Its underside is a 45-deg ramp that
// rests on the wall cleat; clearance lifts it slightly for an easy fit.
//   width    : X extent
//   t        : matches wall cleat thickness
//   ztop     : Z of the ramp's high (wall-side) point = top of wall cleat
//   lip      : how far the hook rises above ztop (becomes backplate-thick band)
//   clr      : seating clearance
module french_cleat_hook(width, t, ztop, lip, clr) {
    zt = ztop + clr;            // lift the whole hook by the clearance
    extrudeYZ(width)
        polygon([[0, zt], [t, zt - t], [t, zt + lip], [0, zt + lip]]);
}

// Convenience: the standoff distance the backplate must sit off the wall.
function cleat_standoff(t) = t;
