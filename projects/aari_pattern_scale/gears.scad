// Gear set for looping mandala patterns: a 96-tooth ring held flat on the
// cloth, and wheels of 30/36/40/45/52 teeth with pen holes on a spiral.
// Pen in a hole, roll the wheel round inside the ring. Lobes = 96/gcd(96, z).
// Build wheels with common/tools/stack_layers.py (bevelled pen holes).
include <params.scad>
use <../../common/openscad/involute_gear.scad>
use <../../common/openscad/double_bevel.scad>

PART  = "ring";   // ring | wheel30 | wheel36 | wheel40 | wheel45 | wheel52
LAYER = -1;
echo("LAYERS", bevel_layers(t_wheel));

fn = 24;
font = "DejaVu Sans:style=Bold";
ring_od = 120;

module pen_circle(d) { rotate(180 / fn) circle(r = circ_r(d / 2, fn), $fn = fn); }

// pen-hole centres: radial step 3 mm, angle step 40 deg, r = 3 .. root - 2.5 - w/2
function spiral_holes(z) =
    let(rmax = root_r(z, gear_m) - 2.5 - w / 2)
    [for (k = [0 : floor((rmax - 3) / 3)]) let(r = 3 + 3 * k, a = 40 * k) [r * cos(a), r * sin(a)]];

module ring() { linear_extrude(t_ring) ring2d(ring_z, gear_m, ring_od); }

module wheel(z) {
    holes = spiral_holes(z);
    // label goes where it is farthest from every pen hole (final review: it ran into one)
    cand = [for (r = [4 : 1 : root_r(z, gear_m) - 4]) for (a = [0 : 10 : 350]) [r * cos(a), r * sin(a)]];
    score = [for (c = cand) min([for (h = holes) norm(c - h)])];
    best = cand[search(max(score), score)[0]];
    bevel_plate(t_wheel, land, layer = LAYER, bevel_outline = false) {
        gear2d(z, gear_m);
        for (p = holes) translate(p) pen_circle(w);
        union() {}
        translate(best) text(str(z), size = 3, font = font, halign = "center", valign = "center");
        union() {}
    }
}

if (PART == "ring") ring();
for (z = wheel_z) if (PART == str("wheel", z)) wheel(z);
