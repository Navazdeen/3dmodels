// Thread test coupon: print FIRST, before any fume extractor part.
// PETG, 0.2 mm layers, 3 walls, no supports, as exported (everything axis-vertical).
//
//   M12 x 1.75 stub  + 3 hex nuts   (hinge axle / cap knob thread)
//   M6  x 1.0  stub  + 3 square nuts (lid screws)
//   Nut notches = clearance: 1 notch 0.15 mm, 2 notches 0.25 mm, 3 notches 0.35 mm (radial, per side)
//
// Screw each nut onto its stub by hand. Pick the TIGHTEST one that runs the full length
// without binding and without wobble; tell Claude the notch count -> thread_clr.

use <threads.scad>

CLRS = [0.15, 0.25, 0.35];
$fn = 64;

module notches(n, face_x, h) {          // n vertical V-grooves on the face at x = face_x
    for (k = [0:n-1]) translate([face_x, (k - (n - 1) / 2) * 2.6, -1])
        rotate([0, 0, 45]) cube([1.1, 1.1, h + 2], center = false);
}

module stub(d, p, len, base_d, base_h) {
    cylinder(d = base_d, h = base_h, $fn = 6);                    // hex base: grip with a spanner
    translate([0, 0, base_h - 0.01])
        intersection() {
            metric_thread(d, p, len, clr = 0);
            thread_chamfer_cutter(d, len, c = p * 0.6);
        }
}

module hex_nut(d, p, af, h, clr, n) {
    difference() {
        cylinder(d = af / cos(30), h = h, $fn = 6);
        translate([0, 0, -1]) metric_thread(d, p, h + 2, clr = clr, internal = true);
        nut_countersink(d, clr, p * 0.6);
        translate([0, 0, h]) mirror([0, 0, 1]) nut_countersink(d, clr, p * 0.6);
        notches(n, af / 2 - 0.55, h);
    }
}

module sq_nut(d, p, s, h, clr, n) {
    difference() {
        translate([-s / 2, -s / 2, 0]) cube([s, s, h]);
        translate([0, 0, -1]) metric_thread(d, p, h + 2, clr = clr, internal = true);
        nut_countersink(d, clr, p * 0.6);
        translate([0, 0, h]) mirror([0, 0, 1]) nut_countersink(d, clr, p * 0.6);
        notches(n, s / 2 - 0.55, h);
    }
}

// ---- layout (about 110 x 52 mm) ----
translate([0, 0, 0])  stub(12, 1.75, 14, 22, 3);
for (i = [0:2]) translate([26 + i * 24, 0, 0]) hex_nut(12, 1.75, 19, 8, CLRS[i], i + 1);
translate([0, 30, 0]) stub(6, 1.0, 12, 13, 3);
for (i = [0:2]) translate([22 + i * 18, 30, 0]) sq_nut(6, 1.0, 13, 8, CLRS[i], i + 1);
