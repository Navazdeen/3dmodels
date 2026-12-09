// Fit-test coupon: pen holes and slots at 5 clearances, pin holes at 3,
// a double-bevelled chalk test edge, and a gear-mesh sample.
// Column i (left to right) is clearance clr_steps[i], marked by i+1 notches
// on the top edge. Print face A down, no supports.
include <params.scad>
use <../../common/openscad/double_bevel.scad>
use <../../common/openscad/involute_gear.scad>

PART = "coupon";   // coupon | mesh_ring | mesh_wheel

clr_steps = [0.1, 0.2, 0.3, 0.4, 0.5];
pin_steps = [0.1, 0.2, 0.3];

cw = 70; ch = 38; fn = 24;
function col_x(i) = 9 + 12 * i;

// a $fn-gon whose flats sit top and bottom, inscribed radius d/2
module pen_circle(d) { rotate(180 / fn) circle(r = circ_r(d / 2, fn), $fn = fn); }

module coupon() {
    difference() {
        bevel_body(t, land) square([cw, ch]);
        bevel_cut(t, land) {
            for (i = [0 : 4]) {
                d = tip_d + clr_steps[i];
                translate([col_x(i), 8]) pen_circle(d);
                translate([col_x(i), 17]) hull() { translate([-4, 0]) pen_circle(d); translate([4, 0]) pen_circle(d); }
            }
            for (i = [0 : 2]) translate([col_x(i), 26]) pen_circle(pin_d + pin_steps[i]);
        }
        // clearance notches on the top edge: i+1 per column, 2 mm apart
        for (i = [0 : 4]) for (j = [0 : i])
            translate([col_x(i) + (j - i / 2) * 2, ch, -1])
                linear_extrude(t + 2) polygon([[-0.6, 0.1], [0.6, 0.1], [0, -1.2]]);
    }
}

module mesh_ring() {
    linear_extrude(t_ring) intersection() {
        ring2d(ring_z, gear_m, 120);
        polygon([[0, 0], [70 * cos(-30), 70 * sin(-30)], [70, 0], [70 * cos(30), 70 * sin(30)]]);
    }
}

module mesh_wheel() {
    linear_extrude(t_wheel) difference() {
        gear2d(30, gear_m);
        translate([6, 0]) pen_circle(w);
    }
}

if (PART == "coupon") coupon();
else if (PART == "mesh_ring") mesh_ring();
else if (PART == "mesh_wheel") mesh_wheel();
