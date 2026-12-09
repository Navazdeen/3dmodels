// Aari pattern scale + gear set: every size lives here.
// Spec: docs/superpowers/specs/2026-12-09-aari-pattern-scale-design.md

// --- owner's caliper measurements (measured/measurements.json, 2026-12-09) ---
MEASURED = true;
pen_d    = 1.0;   // fine pen tip cone, 2.5 mm up from the point
pencil_d = 2.0;   // pencil tip cone, 2.5 mm up from the point
chalk_d  = 2.0;   // chalk point width
pin_d    = 0.6;   // sewing pin shank
clr      = 0.3;   // tip clearance: coupon v0.1 result (owner, 2026-12-09)
pin_clr  = 0.2;   // pin hole clearance: not reported from the coupon, default kept
edge_clr = clr + 0.5;  // pencil/chalk on edges and windows: 0.5 mm more than the pen (owner, 2026-12-09)

// --- derived ---
tip_d  = pen_d;                  // holes and slots are sized for the fine pen (owner decision)
w      = tip_d + clr;            // pen hole diameter and slot width
edge_d = max(pencil_d, chalk_d); // pencil and chalk use edges, windows and curves only

// --- scale ---
scale_size = [200, 80];
t       = 2.5;    // scale thickness
land    = 0.8;    // centred land of the double bevel
min_web = 1.2;    // 3 perimeters at 0.4 nozzle
pitch   = 5;      // compass and dot-grid spacing
bed     = 210;    // usable XY on the Kobra 2 Neo (220 bed)

// --- gears ---
gear_m  = 1;
ring_z  = 96;
wheel_z = [30, 36, 40, 45, 52];
t_ring  = 3.0;
t_wheel = 2.4;

function gcd_(a, b) = b == 0 ? a : gcd_(b, a % b);

assert(pitch - w >= min_web, "pen holes too big for 5 mm pitch");
