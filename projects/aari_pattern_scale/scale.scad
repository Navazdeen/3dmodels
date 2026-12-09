// Aari pattern scale: 200 x 84 mm, 2.5 mm, double-bevelled for use from both faces.
// Systems: compass, dot grids, arc set, mango + leaf windows, divider wheel,
// graduated curve (bottom edge), wave edge (left end), ruler + border slots.
// Print with the labelled face up (z = t), no supports.
include <params.scad>
include <curves.scad>
include <layout.scad>
use <../../common/openscad/double_bevel.scad>

PART = "scale";
LAYER = -1;                    // >= 0: one layer only (stack_layers.py)
echo("LAYERS", bevel_layers(t));
fn = 24;
font = "DejaVu Sans:style=Bold";
groove_w = 0.8;              // >= 0.8 so bed-face grooves survive first-layer squish
label_size = 3;
win_r = (edge_d + edge_clr) / 2;  // windows are cut as a pencil/chalk tip of this radius can trace them

module pen_circle(d) { rotate(180 / fn) circle(r = circ_r(d / 2, fn), $fn = fn); }
module slot(a, b, d) { hull() { translate(a) pen_circle(d); translate(b) pen_circle(d); } }

module outline2d() {
    xr = grad_placed[len(grad_placed) - 1][0];
    polygon(concat(
        [[2, top_y], [2, wave_y0 + 64]],
        [for (i = [len(wave_placed) - 1 : -1 : 0]) wave_placed[i]],
        [[2, grad_placed[0][1]]],
        grad_placed,
        [[xr, top_y]]));
}

module compass2d() {
    translate(compass_o) pen_circle(pin_d + pin_clr);
    for (i = [1 : 16]) translate(compass_o + [5 * i, 0]) pen_circle(w);
}

module grids2d() {
    for (i = [0 : 4], j = [0 : 2]) translate(grid_sq_o + [5 * i, 5 * j]) pen_circle(w);
    for (j = [0 : 2]) for (i = [0 : (j == 1 ? 3 : 4)])
        translate(grid_tri_o + [5 * i + (j == 1 ? 2.5 : 0), j * 5 * sin(60)]) pen_circle(w);
}

module arcs2d() {
    translate(arcs_o) {
        pen_circle(w);
        for (r = [6, 10, 14]) {
            intersection() {
                difference() { circle(r = r + w / 2, $fn = 180); circle(r = r - w / 2, $fn = 180); }
                translate([-r - w, 0]) square([2 * r + 2 * w, r + w]);
            }
            for (s = [-1, 1]) translate([s * r, 0]) circle(d = w, $fn = fn);
        }
    }
}

function _bb(P) = [[min([for (p = P) p[0]]), min([for (p = P) p[1]])], [max([for (p = P) p[0]]), max([for (p = P) p[1]])]];

module traceable(r) { offset(r = r, $fn = 48) offset(delta = -r) children(); }

module windows2d() {
    m = mango(); b = _bb(m);
    traceable(win_r) translate(mango_o - (b[0] + b[1]) / 2) polygon(m);
    traceable(win_r) translate(leaf_o) polygon(leaf());
    translate(divider_o) {
        pen_circle(pin_d + pin_clr);                       // the rosette turns on the sewing pin
        traceable(win_r) translate([0, petal_r0]) polygon(petal(petal_len));
        // see-through index holes: the reference line on the cloth shows through
        a16 = [for (k = [0 : 15]) k * 22.5];
        for (a = a16) rotate(a) translate([mark_r[0], 0]) pen_circle(w);
        for (k = [0 : 11]) let(a = k * 30) if (len([for (b = a16) if (abs(b - a) < 0.01) b]) == 0)
            rotate(a) translate([mark_r[1], 0]) pen_circle(w);
    }
}

module border2d() {
    for (y = border_y) slot([border_x[0], y], [border_x[1], y], w);
}

module groove(p, ang, len_in, len_out = 1) {
    translate(p) rotate(ang) translate([-len_out, -groove_w / 2]) square([len_in + len_out, groove_w]);
}

module ruler_grooves2d() {
    for (i = [0 : 18]) groove([ruler_x0 + 10 * i, top_y], -90, i % 5 == 0 ? 3.5 : 2.5);
}
module grad_grooves2d() {
    for (m = grad_marks_placed) groove([m[0], m[1]], m[2] + 90, 3);
}
module wave_grooves2d() {
    xmin = min([for (p = wave_placed) p[0]]);
    for (p = wave_placed) if (p[0] == xmin) groove(p, 0, 3);
}

module labels2d() {
    for (i = [0 : 18]) translate([ruler_x0 + 10 * i, top_y - 7.6]) text(str(i), size = label_size, font = font, halign = "center");
    for (i = [1 : 8]) translate(compass_o + [10 * i, 2.6]) text(str(i), size = label_size, font = font, halign = "center");
    for (m = grad_marks_placed)
        translate([m[0], m[1]]) rotate(m[2]) translate([0, 4.5]) text(str(m[3]), size = label_size, font = font, halign = "center");
}

// every boolean is 2D per layer (bevel_plate): renders in seconds instead of minutes
module scale() {
    bevel_plate(t, land, layer = LAYER) {
        outline2d();
        union() { compass2d(); grids2d(); arcs2d(); windows2d(); border2d(); }
        union() { ruler_grooves2d(); grad_grooves2d(); wave_grooves2d(); }
        labels2d();
        translate(compass_o) circle(d = 6, $fn = 48);
    }
}

if (PART == "scale") scale();
