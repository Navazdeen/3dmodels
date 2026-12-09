// Aari pattern scale + gear set: every size lives here.
// Spec: docs/superpowers/specs/2026-12-09-aari-pattern-scale-design.md

// --- owner's caliper measurements (placeholders until MEASURED) ---
MEASURED = false;
pen_d    = 0.7;   // fine pen tip diameter      (unmeasured)
pencil_d = 0.7;   // pencil tip diameter         (unmeasured)
chalk_d  = 2.0;   // chalk point diameter        (unmeasured)
pin_d    = 0.6;   // sewing pin shank diameter   (unmeasured)
clr      = 0.3;   // tip clearance, set by the coupon
pin_clr  = 0.2;   // pin hole clearance, set by the coupon

// --- derived ---
tip_d = max(pen_d, pencil_d);   // holes and slots are for pen/pencil only
w     = tip_d + clr;            // pen hole diameter and slot width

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
