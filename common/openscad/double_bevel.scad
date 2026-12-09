// Symmetric double bevel for flat tracing templates.
// The wall goes 45 deg from each face down to a centred land, so a pen or
// chalk tip meets the cloth right at the edge whichever face is down.
// Built as stacked layers (dz ~ print layer height), each an offset of the
// child 2D shape. That's cheap in OpenSCAD 2021 (no minkowski) and exact to
// the print's own layer steps.

// grow at height z: 0 inside the land, rising 1:1 toward each face
function bevel_b(z, t, land) = max(0, abs(z - t / 2) - land / 2);

// circumscribed radius: a $fn-gon whose inscribed circle is r
function circ_r(r, fn) = r / cos(180 / fn);

// Cutter: children() = 2D cut shape S, widened toward both faces.
module bevel_cut(t, land, dz = 0.2) {
    n = ceil(t / dz);
    h = t / n;
    e = 0.01;
    for (i = [0 : n - 1]) {
        z0 = i * h;
        b = bevel_b(z0 + h / 2, t, land);
        translate([0, 0, i == 0 ? -e : z0 - 0.001])
            linear_extrude(h + (i == 0 || i == n - 1 ? e : 0) + 0.002)
                offset(delta = b) children();
    }
}

// Body: children() = 2D outline, shrunk toward both faces.
module bevel_body(t, land, dz = 0.2) {
    n = ceil(t / dz);
    h = t / n;
    for (i = [0 : n - 1]) {
        z0 = i * h;
        b = bevel_b(z0 + h / 2, t, land);
        translate([0, 0, z0 - (i == 0 ? 0 : 0.001)])
            linear_extrude(h + (i == 0 || i == n - 1 ? 0.001 : 0.002))
                offset(delta = -b) children();
    }
}
