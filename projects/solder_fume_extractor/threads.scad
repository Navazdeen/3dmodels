// ISO metric threads for FDM printing.
//
// A thread is a "radial height map": the solid is a stack of rings, and each ring
// point's radius follows the ISO 68-1 basic profile at phase
// (z - pitch * angle / 360). That gives a closed manifold polyhedron without any
// sweeping or self-intersection, so CGAL booleans stay robust.
//
// Print threads with their axis vertical. Recommended radial clearance per side
// comes from thread_test.scad. At 0.2 mm layers a pure radial clearance is not enough (the layer steps eat
// ~0.37 mm radially, 2026-12-07): use clr for the crests and flank for the axial room.
//
// metric_thread(d, pitch, length, clr=0, internal=false, fn=64)
//   external (bolt) : major Ø = d - 2*ext_clr where ext_clr = internal ? 0 : clr
//   internal (cutter for a nut): major Ø = d + 2*clr, slightly deeper root, use with difference()
// thread_chamfer_cutter(d, length, c) : cones that put a 45° lead-in on both ends of a bolt
// nut_countersink(d, clr, depth)     : 90° countersink cone for a nut entry, apex down

function _iso_prof(u) =        // u in [0,1): 1 = crest (major), 0 = root (minor)
    u < 1/16  ? 1 :
    u < 6/16  ? 1 - (u - 1/16) / (5/16) :
    u < 10/16 ? 0 :
    u < 15/16 ? (u - 10/16) / (5/16) : 1;

function _mod(a, m) = a - m * floor(a / m);

// flank (internal only): extra axial gap per flank, mm. FDM layers print each flank as steps standing
// half a layer proud, which eats axial room; widening the groove buys it back without losing thread depth.
module metric_thread(d, pitch, length, clr = 0, internal = false, fn = 64, spp = 16, flank = 0) {
    H      = 0.8660254 * pitch;
    depth  = 0.5413 * pitch;          // same profile both ways: the clearance is a pure radial offset
    r_maj  = d / 2 + (internal ? clr : -clr);
    r_min  = r_maj - depth;
    N      = is_undef($tq) ? fn : max(16, round(fn * $tq));        // $tq < 1: coarse preview threads (viewer only)
    M      = max(2, ceil(length / (pitch / (is_undef($tq) ? spp : max(4, round(spp * $tq))))));   // spp = z steps per pitch
    pts = concat(
        [for (j = [0:M], i = [0:N-1])
            let(z = j * length / M, a = i * 360 / N,
                u = _mod(z - pitch * a / 360, pitch) / pitch,
                fa = internal ? flank / pitch : 0,
                pr = max(_iso_prof(_mod(u - fa, 1)), _iso_prof(_mod(u + fa, 1))),
                r = r_min + (r_maj - r_min) * pr)
            [r * cos(a), r * sin(a), z]],
        [[0, 0, 0], [0, 0, length]]);
    B = (M + 1) * N; T = B + 1;
    function P(j, i) = j * N + (i % N);
    faces = concat(
        [for (j = [0:M-1], i = [0:N-1]) [P(j,i), P(j+1,i), P(j+1,i+1)]],
        [for (j = [0:M-1], i = [0:N-1]) [P(j,i), P(j+1,i+1), P(j,i+1)]],
        [for (i = [0:N-1]) [B, P(0,i), P(0,i+1)]],
        [for (i = [0:N-1]) [T, P(M,i+1), P(M,i)]]);
    polyhedron(points = pts, faces = faces, convexity = 6);
}

// 45° lead-in on both ends of a bolt of length L: intersect the thread with this.
module thread_chamfer_cutter(d, length, c = 1.0) {
    r = d / 2 + 0.5;
    hull() {
        translate([0, 0, 0])          cylinder(h = 0.01, r = d / 2 - c);
        translate([0, 0, c + 0.5])    cylinder(h = length - 2 * c - 1, r = r);   // 45° from d/2 - c
        translate([0, 0, length - 0.01]) cylinder(h = 0.01, r = d / 2 - c);
    }
}

// 90° countersink at a nut entry (opening at z = 0, pointing into +z)
module nut_countersink(d, clr = 0.25, depth = 1.0) {
    translate([0, 0, -0.01]) cylinder(h = depth + 0.01, r1 = d / 2 + clr + depth, r2 = d / 2 + clr - 0.01, $fn = 64);
}
