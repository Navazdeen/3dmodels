// Thread test coupon: print FIRST, before any fume extractor part.
// v2 (2026-12-07): PLA, 0.2 mm layers, 3 walls, no supports, as exported (everything axis-vertical).
// v1 nuts (pure radial 0.15/0.25/0.35) all jammed after 1.5-2.5 turns: the 0.2 mm layer steps eat ~0.37 mm
// radially. v2 nuts add an axial flank gap and bracket the design values of fume_extractor.scad.
//
//   M12 x 1.75 stub  + 3 hex nuts   (hinge axle / cap knob thread)
//   M6  x 1.0  stub  + 3 square nuts (lid screws)
//   Nut notches: 1 = tighter, 2 = middle, 3 = looser   (radial clr / flank gap, mm). Result 2026-12-07: 3 on both.
//     M12: 1 = 0.25/0.15   2 = 0.30/0.15   3 = 0.35/0.15      (left after 0.2 slicing ~ +0.14 / +0.19 / +0.24)
//     M6 : 1 = 0.20/0.15   2 = 0.25/0.15   3 = 0.30/0.15      (~ +0.05 / +0.10 / +0.15)
//
// Screw each nut onto its stub by hand ALL THE WAY DOWN to the base (the first 1-2 turns are lead-in and
// prove nothing). Pick the TIGHTEST one that runs the full length without binding or wobble.

use <threads.scad>

M12 = [[0.25, 0.15], [0.30, 0.15], [0.35, 0.15]];   // [radial clr, flank]
M6  = [[0.20, 0.15], [0.25, 0.15], [0.30, 0.15]];
$fn = 64;

module notches(n, face_x, h) {          // n vertical V-grooves on the face at x = face_x
    for (k = [0:n-1]) translate([face_x, (k - (n - 1) / 2) * 2.6, -1])
        rotate([0, 0, 45]) cube([1.1, 1.1, h + 2], center = false);
}

module stub(d, p, len, base_d, base_h) {
    cylinder(d = base_d, h = base_h, $fn = 6);                    // hex base: grip with a spanner
    translate([0, 0, base_h - 0.01])
        intersection() {
            metric_thread(d, p, len, clr = 0, spp = d > 8 ? 32 : 24);
            thread_chamfer_cutter(d, len, c = p * 0.6);
        }
}

module hex_nut(d, p, af, h, clr, n, flank = 0) {
    difference() {
        cylinder(d = af / cos(30), h = h, $fn = 6);
        translate([0, 0, -1]) metric_thread(d, p, h + 2, clr = clr, internal = true, spp = d > 8 ? 32 : 24, flank = flank);
        nut_countersink(d, clr, p * 0.6);
        translate([0, 0, h]) mirror([0, 0, 1]) nut_countersink(d, clr, p * 0.6);
        notches(n, af / 2 - 0.55, h);
    }
}

module sq_nut(d, p, s, h, clr, n, flank = 0) {
    difference() {
        translate([-s / 2, -s / 2, 0]) cube([s, s, h]);
        translate([0, 0, -1]) metric_thread(d, p, h + 2, clr = clr, internal = true, spp = d > 8 ? 32 : 24, flank = flank);
        nut_countersink(d, clr, p * 0.6);
        translate([0, 0, h]) mirror([0, 0, 1]) nut_countersink(d, clr, p * 0.6);
        notches(n, s / 2 - 0.55, h);
    }
}

// ---- layout (about 110 x 52 mm) ----
translate([0, 0, 0])  stub(12, 1.75, 14, 22, 3);
for (i = [0:2]) translate([26 + i * 24, 0, 0]) hex_nut(12, 1.75, 19, 8, M12[i][0], i + 1, M12[i][1]);
translate([0, 30, 0]) stub(6, 1.0, 12, 13, 3);
for (i = [0:2]) translate([22 + i * 18, 30, 0]) sq_nut(6, 1.0, 13, 8, M6[i][0], i + 1, M6[i][1]);
