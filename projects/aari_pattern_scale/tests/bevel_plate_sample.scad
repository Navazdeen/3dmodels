// Same sample as bevel_sample.scad, built with bevel_plate (2D per layer).
include <../params.scad>
use <../../../common/openscad/double_bevel.scad>
PART = "bevel_plate_sample";
LAYER = -1;
echo("LAYERS", bevel_layers(t));

bevel_plate(t, land, layer = LAYER) {
    square([20, 20]);
    translate([10, 10]) circle(r = circ_r(w / 2, 24), $fn = 24);
    translate([2, 2]) square([0.6, 4]);      // groove, both faces
    translate([15, 15]) square([2, 2]);      // top-only label
    translate([15, 4]) circle(d = 3, $fn = 24); // top dimple
}
