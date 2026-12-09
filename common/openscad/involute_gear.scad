// Involute spur gears, external and internal (ring), as 2D outlines.
// In-repo on purpose (no external libraries without the owner's OK).
// Angles in degrees. m = module, pa = pressure angle, backlash in mm at the
// pitch circle (thins external teeth, widens ring tooth spaces).

function pitch_r(z, m) = m * z / 2;
function root_r(z, m)  = pitch_r(z, m) - 1.25 * m;

// involute function in degrees: inv(a) = tan(a) - a  (a in radians)
function inv_deg(a) = (tan(a) - a * PI / 180) * 180 / PI;

// half-angle of a tooth-like bump at radius r, given its half-angle at pitch
function _half(r, rp, rb, pa, hp) =
    let(rr = max(r, rb), ar = acos(rb / rr))
    max(0, hp + inv_deg(pa) - inv_deg(ar));

// Generic profile: z bumps centred on k*360/z, each with involute flanks,
// tip radius rp+add, root radius rp-ded, half-angle hp at the pitch circle.
function _profile(z, m, pa, add, ded, hp, steps) =
    let(rp = pitch_r(z, m), rb = rp * cos(pa), r0 = rp - ded, r1 = rp + add,
        rs = [for (i = [0 : steps]) r0 + (r1 - r0) * i / steps])
    [for (k = [0 : z - 1]) let(c = k * 360 / z)
        each concat(
            [for (r = rs) let(a = c - _half(r, rp, rb, pa, hp)) [r * cos(a), r * sin(a)]],
            [for (i = [steps : -1 : 0]) let(r = rs[i], a = c + _half(r, rp, rb, pa, hp)) [r * cos(a), r * sin(a)]]
        )];

// External gear outline (closed, CCW).
function gear_points(z, m, pa = 20, backlash = 0.1, steps = 8) =
    _profile(z, m, pa, m, 1.25 * m, 90 / z - backlash / (2 * pitch_r(z, m)) * 180 / PI, steps);

// Ring gear hole outline: the tooth spaces are the bumps (tips at rp+1.25m,
// ring tooth tips at rp-m).
function ring_points(z, m, pa = 20, backlash = 0.1, steps = 8) =
    _profile(z, m, pa, 1.25 * m, m, 90 / z + backlash / (2 * pitch_r(z, m)) * 180 / PI, steps);

module gear2d(z, m, pa = 20, backlash = 0.1) { polygon(gear_points(z, m, pa, backlash)); }

module ring2d(z, m, od, pa = 20, backlash = 0.1) {
    difference() { circle(d = od, $fn = 360); polygon(ring_points(z, m, pa, backlash)); }
}
