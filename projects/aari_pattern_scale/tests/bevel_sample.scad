// Test sample: 20 x 20 bevelled plate with one pen hole at (10, 10).
include <../params.scad>
use <../../../common/openscad/double_bevel.scad>
PART = "bevel_sample";

difference() {
    bevel_body(t, land) square([20, 20]);
    bevel_cut(t, land) translate([10, 10]) circle(r = circ_r(w / 2, 24), $fn = 24);
}
