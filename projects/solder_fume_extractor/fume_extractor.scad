// Cordless solder fume extractor: option B (magnetic grill, tilting head)
// Spec: docs/superpowers/specs/2026-12-07-solder-fume-extractor-design.md
//
// Parts (PART=...), each exported in its PRINT orientation, bed at z = 0:
//   head    : fan housing, printed back-down          1x
//   grill   : hex grill + carbon pad cage, face-down  1x
//   axle    : hollow M12 hinge axle, flange down      2x
//   knob    : M12 cap knob, open end down             2x
//   arm_r / arm_l : yoke arms, lying on outer face    1x each (arm_r carries the wire channel)
//   base    : battery/electronics shell, top-down     1x
//   lid     : electronics tray = bottom lid           1x
//   screw   : printed M6 countersunk lid screw        4x
//   assembly: everything in place (TILT = head tilt, deg, + = aim down)
//
// Hardware: 1x 6025 12 V fan + 4x M3x30 self-tap, 4x M3x10 self-tap (arms),
//           8x magnet Ø4x2, 60x60x10 carbon pad, 2x 18650 (2S, nickel strip), boards below.
// World frame: X right, Y back (front = -Y), Z up, base bottom at z = 0.
// Values marked MEASURE come from seller listings: check them against your parts.

use <threads.scad>

PART = "assembly";
TILT = 15;
GROUP = "all";      // render_views.py colour groups
module paint(c) { if (GROUP == "all") color(c) children(); else if (str(c) == GROUP) children(); }

$fn = 64;
eps = 0.01;

/* ---------------- fits (memory: fdm-fit-design-spec) ---------------- */
// Printed threads at 0.2 mm layers: the layer steps eat ~0.37 mm of pure radial clearance (simulated on the
// sliced STLs, 2026-12-07: the 0.35 coupon nuts and the v1.3 knob jammed after 1.5-2.5 turns). So the nut
// cutters get a moderate radial clr for crest/root plus an axial flank gap. Left after 0.2 mm slicing:
// coupon v2 picked the loosest nuts: M12 0.35/0.15 (+0.24 mm left after slicing, 63 % of the depth engaged),
// M6 0.30/0.15 (+0.15 mm, 44 %). So the real prints need ~0.1 mm more than the sliced-STL simulation says.
m12_clr = 0.35; m12_flank = 0.15;   // coupon v2 (2026-12-07): the 3-notch nuts ran full length on both threads
m6_clr  = 0.30; m6_flank  = 0.15;
m12_spp = 32;   m6_spp = 24;           // rings per pitch: coarser ones fill the profile's inside corners
slide_clr  = 0.25;   // grill cage in head opening, lid in shell
snug_clr   = 0.15;   // hex flange, boards that must not rattle
loose_clr  = 0.30;   // board pockets
bore_clr   = 0.20;   // axle in arm (rotating)
mag_d = 4.2; mag_h = 1.35;  // Ø4 x 1.3 magnet (user, 2026-12-07), pocket 0.05 deeper so the face sits flush

/* ---------------- fan + filter ---------------- */
fan_s = 60; fan_t = 25; fan_hole_c = 50; fan_screw_d = 2.5;
pad_s = 60; pad_t = 10;

/* ---------------- head ---------------- */
hw = 82; hh = 82; hdp = 45; h_rc = 8; h_front_r = 3;   // head W x H x depth
h_rear = 2.4; h_plenum = 4.6;            // rear wall, air gap behind the fan
cage_wall = 1.2;
cage_o = pad_s + 0.4 + 2 * cage_wall;    // 62.8 pad cage outer
open_s = cage_o + 2 * slide_clr;         // 63.3 head opening
open_r = 4 + slide_clr;
plate_s = 74; plate_t = 3; plate_r = 6;  // grill plate
rec_s = plate_s + 2 * slide_clr;         // 74.5 front recess
mag_xy = 32.8;                           // magnet centres (±, ±)
fan_z0 = h_rear + h_plenum;              // fan back face (head frame z = depth from back)

/* ---------------- hinge ---------------- */
axle_h  = 48;            // axle above base top
rose_n  = 24;            // 15° steps
rose_ri = 7; rose_ro = 11;   // teeth stop 1 mm inside the r12 bosses
rose_th = 1.0; rose_boss = 1.5;
arm_t   = 8;
arm_x0  = hw / 2 + rose_boss + rose_th;  // 43.5 arm inner (valley) face
arm_xc  = arm_x0 + arm_t / 2;            // 47.5
axle_d  = 12; axle_bore = 5;
flange_af = 17.0; flange_t = 4.3; pocket_af = flange_af + 2 * snug_clr; pocket_d = 4.5;
wall_in = open_s / 2;                    // 31.65 head side wall inner face
smooth_len = (arm_x0 + arm_t - 0.5) - (wall_in + pocket_d);   // flange top to 0.5 inside arm outer face
thr_len = 10;
win_ang = 165; win_half = 55; win_h = 4;
knob_d = 24; knob_l = 18; knob_thr = 10.5;

/* ---------------- base ---------------- */
bw = 112; bd = 100; bh = 36; b_rc = 14; wall = 2.4; top_t = 2.4;
b_tear = 6; b_botr = 1.2;
lid_t = 3.6;
ceil_z = bh - top_t;
boss6 = [bw / 2 - wall - 8.5, bd / 2 - wall - 8.5];   // countersink stays 1.3 mm inside the lid edge   // M6 lid boss centres (±, ±)
m6_len = 12.5;

// HW-687 PWM board (web: 30 x 24, pot B100K + switch, M7x0.75 bushing, nut 10 AF x 1.8)
pwm_l = 30; pwm_w = 24; pwm_x = 26; pot_dx = 2;   // pot axis offset from board centre   MEASURE
pwm_stand = 4; pot_axis_h = 7.0;                  // pot axis above PCB top            MEASURE
pot_x = pwm_x + pot_dx;
pot_z = lid_t + pwm_stand + 1.6 + pot_axis_h;     // 15.8 knob axis height
bush_d = 7.0 + 0.4; nut_af = 10 + 0.4; nut_t = 1.8 + 0.2; pot_boss = 1.1;

// Type-C boost charger 37 x 18 (USB-C at the rear end; CR/OK LEDs at the far end)
chg_l = 37; chg_w = 18; chg_x = 12; chg_post = 2;   // rim 1.65..22.35: clear of the cell stop bar and the MT3608 rim
usb_w = 8.94 + 0.76; usb_hgt = 3.26 + 0.64; usb_over = 0.8;   // MEASURE receptacle overhang past PCB
chg_y1 = bd / 2 - wall - slide_clr - 0.2;   // rear PCB edge, 0.2 before the USB filler tongue
chg_z = lid_t + chg_post;                   // PCB bottom
usb_z = chg_z + 1.6 + 1.63;
led_from_end = 5; led_dx = 2.5;             // MEASURE

// MT3608 36 x 17 x 6.25 (set 12 V on the bench before closing the base)
mt_l = 36; mt_w = 17; mt_x = 33; mt_y1 = 29;   // rim ends y 30.35, below the rear-right M6 boss; above the PWM board

// HX-2S-JH10 BMS 40 x 17 x 3.5
bms_l = 40; bms_w = 17; bms_t = 3.5; bms_x = -13; bms_y = -36;   // front, between the front-left M6 boss and the PWM board, in front of the cells
bms_rail = 1.5;

// 2 x 18650 as a 2S pack (nickel strip), lying front-to-back on the left
cell_d = 18.5; cell_len = 66; cell_xs = [-28.3, -8.8]; cell_y = 10; cell_rise = 1.5;   // inboard of the M6 bosses (x <= -39.1)
cell_z = lid_t + cell_rise + cell_d / 2;

/* =================== helpers =================== */
function tear_in(t, r) = let(c = r * (1 - sqrt(0.5)))
    t >= r ? 0 : t <= c ? 2 * c - t : r - sqrt(r * r - (r - t) * (r - t));
function fil_in(t, r) = t >= r ? 0 : r - sqrt(r * r - (r - t) * (r - t));

module rrect(w, d, r) { r2 = max(min(r, w / 2 - eps, d / 2 - eps), 0.2); offset(r = r2) square([w - 2 * r2, d - 2 * r2], center = true); }

// Rounded box: footprint w x d with corner radius rc, height h. Bottom edge r_bot, top edge r_top.
// *_tear = 45° teardrop fillet: printable when that face is on the bed.
module pod(w, d, h, rc, r_bot = 0, bot_tear = false, r_top = 0, top_tear = false, n = 8) {
    zb = r_bot > 0 ? [for (i = [0:n]) r_bot * i / n] : [0];
    zt = r_top > 0 ? [for (i = [0:n]) h - r_top * (n - i) / n] : [h];
    hull() for (z = concat(zb, zt)) {
        i = (r_bot > 0 && z <= r_bot) ? (bot_tear ? tear_in(z, r_bot) : fil_in(z, r_bot))
          : (r_top > 0 && z >= h - r_top) ? (top_tear ? tear_in(h - z, r_top) : fil_in(h - z, r_top)) : 0;
        translate([0, 0, min(max(z, 0), h - eps)]) linear_extrude(eps) rrect(w - 2 * i, d - 2 * i, rc - i);
    }
}

module teardrop_x(d, l) {   // hole along X, pointed toward +Z (print-up)
    rotate([0, 90, 0]) linear_extrude(l, center = true)
        hull() { circle(d / 2); translate([-d / 2 * sqrt(2), 0]) square(0.01, center = true); }
}

// 24-tooth radial rosette in the XY plane, teeth pointing +Z, valleys at z = 0.
// One closed polyhedron (sawtooth ring ri..ro sitting on a base down to z = -b): no
// tooth-to-tooth unions, so CGAL leaves no slivers.
module rosette(n = rose_n, ri = rose_ri, ro = rose_ro, h = rose_th, phase = 0, b = 0.3, flat = 1.5) {
    // per tooth: valley start, valley end (flat, `flat` deg wide), crest. Mating rosettes then meet
    // with ~0.2 mm normal clearance on the flanks instead of coincident faces.
    P = 360 / n; m = 3 * n;
    th = [for (k = [0:n-1], q = [0:2]) phase - P / 2 + k * P + (q == 0 ? -flat / 2 : q == 1 ? flat / 2 : P / 2)];
    zt = [for (k = [0:n-1], q = [0:2]) q == 2 ? h : 0];
    function I(j) = j % m; function O(j) = m + j % m; function IB(j) = 2 * m + j % m; function OB(j) = 3 * m + j % m;
    pts = concat([for (j = [0:m-1]) [ri * cos(th[j]), ri * sin(th[j]), zt[j]]],
                 [for (j = [0:m-1]) [ro * cos(th[j]), ro * sin(th[j]), zt[j]]],
                 [for (j = [0:m-1]) [ri * cos(th[j]), ri * sin(th[j]), -b]],
                 [for (j = [0:m-1]) [ro * cos(th[j]), ro * sin(th[j]), -b]]);
    faces = [for (j = [0:m-1]) each [
        [I(j), I(j+1), O(j+1)], [I(j), O(j+1), O(j)],
        [IB(j), OB(j), OB(j+1)], [IB(j), OB(j+1), IB(j+1)],
        [OB(j), O(j), O(j+1)], [OB(j), O(j+1), OB(j+1)],
        [IB(j), IB(j+1), I(j+1)], [IB(j), I(j+1), I(j)]]];
    polyhedron(points = pts, faces = faces, convexity = 4);
}

module hexgrid(s, cell = 6.2, hex_r = 2.65) {   // 2D hex holes inside an s x s square
    for (j = [-8:8], i = [-8:8]) {
        x = i * cell + (abs(j) % 2) * cell / 2; y = j * cell * 0.866;
        if (abs(x) + hex_r < s / 2 && abs(y) + hex_r < s / 2) translate([x, y]) rotate(30) circle(hex_r, $fn = 6);
    }
}

/* =================== HEAD (head frame: z = depth from back, y = height) =================== */
module head() {
    difference() {
        union() {
            pod(hw, hh, hdp, h_rc, r_bot = 6, bot_tear = true, r_top = h_front_r);
            for (s = [-1, 1]) translate([s * hw / 2, 0, hdp / 2]) rotate([0, s * 90, 0]) {
                translate([0, 0, -1]) cylinder(r = rose_ro + 1, h = 1 + rose_boss);
                translate([0, 0, rose_boss - eps]) rosette();
            }
        }
        // front recess for the grill plate + opening down to the plenum
        translate([0, 0, hdp - plate_t]) linear_extrude(plate_t + 1) rrect(rec_s, rec_s, plate_r + slide_clr);
        translate([0, 0, h_rear]) linear_extrude(hdp) rrect(open_s, open_s, open_r);
        // magnet pockets in the recess floor
        for (x = [-1, 1], y = [-1, 1]) translate([x * mag_xy, y * mag_xy, hdp - plate_t - mag_h]) cylinder(d = mag_d, h = mag_h + 1, $fn = 32);
        // finger scoop at the top edge of the recess (pry the grill off)
        translate([0, rec_s / 2, hdp - plate_t]) scale([1, 0.8, 1]) cylinder(r = 8, h = plate_t + 1);   // breaks cleanly through the top edge
        // rear exhaust slots
        translate([0, 0, -1]) linear_extrude(h_rear + 2) difference() {
            intersection() { circle(r = 28); for (y = [-21:7:21]) translate([0, y]) square([60, 3.2], center = true); }
            for (x = [-1, 1], y = [-1, 1]) translate([x * fan_hole_c / 2, y * fan_hole_c / 2]) circle(r = 5);
        }
        // hinge: axle holes (teardrop, print-up = +z) and hex flange pockets in the side walls
        for (s = [-1, 1]) {
            translate([s * (hw / 2 + 2), 0, hdp / 2]) teardrop_x(axle_d + 2 * bore_clr, hw / 2);
            translate([s * (wall_in + pocket_d / 2 - eps), 0, hdp / 2])
                rotate([0, 90, 0]) rotate([0, 0, 30]) cylinder(d = pocket_af / cos(30), h = pocket_d, center = true, $fn = 6);
        }
        // fan-wire groove on the right inner wall: plenum -> right axle bore
        translate([wall_in - 1.5, -1.5, h_rear]) cube([2, 3, hdp / 2 - h_rear]);
    }
    // fan bosses (fan back face rests on them; M3x30 from the front)
    for (x = [-1, 1], y = [-1, 1]) translate([x * fan_hole_c / 2, y * fan_hole_c / 2, h_rear - eps])
        difference() { cylinder(d = 7, h = h_plenum + eps); translate([0, 0, -1.4]) cylinder(d = fan_screw_d, h = h_plenum + 2); }
}

/* =================== GRILL (front face on the bed) =================== */
module grill() {
    difference() {
        union() {
            pod(plate_s, plate_s, plate_t, plate_r, r_bot = 2, bot_tear = true);
            translate([0, 0, plate_t - eps]) linear_extrude(pad_t - 0.5) difference() {   // stops 0.5 short of the fan face
                rrect(cage_o, cage_o, 4); rrect(cage_o - 2 * cage_wall, cage_o - 2 * cage_wall, 3);
            }
        }
        translate([0, 0, -1]) linear_extrude(plate_t + 2) hexgrid(cage_o - 2 * cage_wall - 2);
        for (x = [-1, 1], y = [-1, 1]) translate([x * mag_xy, y * mag_xy, plate_t - mag_h]) cylinder(d = mag_d, h = mag_h + 1, $fn = 32);
    }
}

/* =================== AXLE (axle frame: z along the axle, flange at z = 0) =================== */
win_z0 = flange_t + (arm_x0 + arm_t / 2) - (wall_in + pocket_d) - win_h / 2;
module axle() {
    difference() {
        union() {
            rotate([0, 0, 0]) cylinder(d = flange_af / cos(30), h = flange_t, $fn = 6);   // vertices on ±X
            translate([0, 0, flange_t - eps]) cylinder(d = axle_d, h = smooth_len + eps);
            translate([0, 0, flange_t + smooth_len - eps]) intersection() {
                metric_thread(axle_d, 1.75, thr_len, clr = 0, fn = 64, spp = m12_spp);
                thread_chamfer_cutter(axle_d, thr_len, c = 1.0);
            }
        }
        translate([0, 0, -1]) cylinder(d = axle_bore, h = 100, $fn = 32);
        translate([0, 0, -eps]) cylinder(h = 1, r1 = axle_bore / 2 + 1, r2 = axle_bore / 2, $fn = 32);   // smooth wire entry
        // wire window: sector win_ang ± win_half inside the arm
        translate([0, 0, win_z0]) linear_extrude(win_h)
            polygon(concat([[0, 0]], [for (a = [win_ang - win_half:5:win_ang + win_half]) 10 * [cos(a), sin(a)]]));
    }
}

/* =================== KNOB (open end down) =================== */
module knob() {
    difference() {
        union() {
            pod(knob_d, knob_d, knob_l, knob_d / 2 - 0.01, r_bot = 0.8, bot_tear = true, r_top = 3);
            for (k = [0:17]) rotate(k * 20) translate([knob_d / 2, 0, 2]) cylinder(d = 3, h = knob_l - 5, $fn = 16);
        }
        translate([0, 0, -1]) metric_thread(axle_d, 1.75, knob_thr + 1, clr = m12_clr, internal = true, fn = 64, spp = m12_spp, flank = m12_flank);
        nut_countersink(axle_d, m12_clr, 1.0);
        translate([0, 0, knob_thr - eps]) cylinder(h = axle_d / 2 + m12_clr + 0.2, r1 = axle_d / 2 + m12_clr, r2 = 0, $fn = 48);   // 45° roof
    }
}

/* =================== ARMS (arm frame: x = 0 inner valley face .. arm_t outer, z = 0 at base top) =================== */
arm_foot = 32; arm_foot_h = 8; arm_boss_r = 12;
tenon = [arm_t - 0.6, 16, 4];   // fits the base slot as before (x 0.3 .. 7.7)
module arm_profile() { hull() { translate([-arm_foot / 2, 0]) square([arm_foot, arm_foot_h]); translate([0, axle_h]) circle(arm_boss_r); } }
module yz_extrude(x0, x1) { multmatrix([[0, 0, 1, 0], [1, 0, 0, 0], [0, 1, 0, 0]]) translate([0, 0, x0]) linear_extrude(x1 - x0) children(); }
module arm(channel = true) {
    difference() {
        union() {
            hull() {
                yz_extrude(0, arm_t) offset(-0.6) arm_profile();
                yz_extrude(0.6, arm_t - 0.6) arm_profile();
            }
            // tenon: the bed-side (outer) face is bevelled at 45° from the arm foot's chamfer line, so in print it grows out
            // of the bed instead of starting 0.3 mm up in the air; the inner face still locates it in the base slot
            translate([0, tenon[1] / 2, 0]) rotate([90, 0, 0]) linear_extrude(tenon[1])
                polygon([[(arm_t - tenon[0]) / 2, eps], [arm_t - 0.6, eps], [arm_t - 0.6 - tenon[2], -tenon[2]], [(arm_t - tenon[0]) / 2, -tenon[2]]]);
            translate([eps, 0, axle_h]) rotate([0, -90, 0]) rosette(phase = 180 / rose_n);   // teeth toward the head (-X)
        }
        translate([-5, 0, axle_h]) rotate([0, 90, 0]) cylinder(d = axle_d + 2 * bore_clr, h = arm_t + 10);
        for (y = [-12, 12]) translate([arm_t / 2, y, -1]) cylinder(d = 2.5, h = 11, $fn = 20);
        if (channel) wire_slot();
    }
    // clip ribs: the slot narrows to wire_clip just under the cover, so the lead stays in while the cover goes on
    // ribs at the top of the narrow slot, 45 deg both ways in print (x is print height), 4 mm long
    if (channel) for (z = clip_zs, sy = [-1, 1]) translate([0, 0, z - 2]) linear_extrude(4)
        polygon([[slope_x, sy * (wire_w / 2 + 0.3)], [slope_x, sy * wire_w / 2], [slope_x - 0.5, sy * wire_clip / 2],
                 [slope_x - 1.0, sy * wire_w / 2], [slope_x - 1.0, sy * (wire_w / 2 + 0.3)]]);
}

/* =================== FAN-WIRE SLOT + SLIDING COVER (right arm, arm frame) ===================
   The fan lead lies in a slot open on the arm's outer face (the bed face, so no supports). A strip slides up into a
   60° dovetail rebate over it from the bottom before the arm goes into the base. The rebate's closed top end (under
   the knob) and the floor of the base's tenon slot trap it; the 0.2 mm clearance follows the sliding-fit rule. */
wire_w   = 3.4;                    // slot width (fan lead 2 x 26 AWG, ~1.3 x 2.6 flat)
wire_clip = 2.4;                   // gap between the clip ribs (0.5 each)
slot_x0  = 2.0;                    // slot floor (inner side), open to arm_t
slot_dp  = arm_t - slot_x0 - 1.6;  // slot depth below the rebate
dv_d     = 1.6;                    // rebate depth
dv_w     = 5.4;                    // rebate width at the arm face
dv_ang   = 60;                     // flank angle to the face
dv_top   = axle_h - 10.5;          // closed top end, hidden under the knob (r 12)
cov_clr  = 0.10;                   // snug: 0.20 (sliding) printed too loose (2026-12-08); wire_cover_test brackets it
cov_t    = dv_d - 0.1 - 0.2;       // 0.1 behind, 0.2 below the face: never proud under the knob
cov_bot  = -tenon[2];              // foot in the base's tenon slot, 0.2 above its floor
clip_zs  = [8, 20, 30];
function dv_half(x) = dv_w / 2 + (arm_t - x) / tan(dv_ang);      // rebate half width at depth x (arm frame)
module dv_section(c = 0) offset(delta = -c) polygon([[arm_t + 1, -dv_half(arm_t + 1)], [arm_t - dv_d, -dv_half(arm_t - dv_d)],
                                                   [arm_t - dv_d, dv_half(arm_t - dv_d)], [arm_t + 1, dv_half(arm_t + 1)]]);
dv_floor = arm_t - dv_d;            // 6.4
slope_x  = dv_floor - (dv_half(dv_floor) - wire_w / 2);   // 45 deg from the rebate corners down to the slot walls
module wire_slot() {
    // slot + 45 deg shoulders + dovetail as one section: every ceiling in print is 45 deg or a 3.4 mm bridge
    translate([0, 0, -tenon[2] - 1]) linear_extrude(dv_top + tenon[2] + 1)
        polygon([[slot_x0, -wire_w / 2], [slope_x, -wire_w / 2], [dv_floor, -dv_half(dv_floor)], [arm_t + 1, -dv_half(arm_t + 1)],
                 [arm_t + 1, dv_half(arm_t + 1)], [dv_floor, dv_half(dv_floor)], [slope_x, wire_w / 2], [slot_x0, wire_w / 2]]);
    translate([slot_x0, -wire_w / 2, -tenon[2] - 1]) cube([arm_t - slot_x0 + 1, wire_w, axle_h + tenon[2] + 1]);   // on up to the bore
    // the tenon is cut back under the rebate so the cover can slide in from below
    translate([dv_floor - 0.2, -dv_half(dv_floor) - 0.4, -tenon[2] - 1]) cube([dv_d + 1.2, 2 * dv_half(dv_floor) + 0.8, tenon[2] + 1 + eps]);
}
module wire_cover_asm(cov_clr = cov_clr) difference() {            // in place, arm frame
    intersection() {
        translate([0, 0, cov_bot]) linear_extrude(dv_top - cov_clr - cov_bot) dv_section(cov_clr);
        translate([arm_t - dv_d + 0.1, -10, cov_bot - 1]) cube([cov_t, 20, dv_top + 10]);
        // square 0.45 mm land on the long edges instead of a knife edge (still 0.3 under each dovetail lip)
        let(yl = dv_half(arm_t - dv_d + 0.65) - cov_clr / sin(dv_ang)) translate([0, -yl, cov_bot - 1]) cube([arm_t + 1, 2 * yl, dv_top + 10]);
    }
    // the foot drops into the base's tenon slot (outer wall at x 7.85): 0.2 thinner there, 0.25 clear of the wall
    translate([7.6, -10, cov_bot - 1]) cube([5, 20, -cov_bot + 1]);
}
module wire_cover(c = cov_clr) translate([0, 0, -(arm_t - dv_d + 0.1)]) rotate([0, -90, 0]) wire_cover_asm(c);   // wide (inner) face on the bed
// fit test: 1/2/3 dots by the foot = 0.05/0.10/0.15 mm on the flanks; keep the one that slides in firmly and stays
cov_test = [0.05, 0.10, 0.15];
module wire_cover_test() for (k = [0:2]) translate([0, k * 9, 0]) difference() {
    wire_cover(cov_test[k]);
    for (d = [0:k]) translate([-2 - d * 2, 0, 0.9]) cylinder(d = 1.2, h = 1, $fn = 16);
}

/* =================== BASE SHELL (assembled orientation) =================== */
module pot_notch()  { translate([pot_x, -bd / 2 - 1, 0]) { rotate([-90, 0, 0]) translate([0, -pot_z, 0]) cylinder(d = bush_d, h = wall + pot_boss + 2); translate([-bush_d / 2, 0, -1]) cube([bush_d, wall + pot_boss + 2, pot_z + 1]); } }
module nut_recess() { translate([pot_x, -bd / 2 - 1, pot_z]) rotate([-90, 0, 0]) rotate([0, 0, 30]) cylinder(d = nut_af / cos(30), h = 1 + nut_t, $fn = 6); }
module usb_notch()  {
    translate([chg_x, bd / 2 - wall - 1, 0]) {
        translate([0, 0, usb_z]) rotate([-90, 0, 0]) linear_extrude(wall + 2) rrect(usb_w, usb_hgt, 1.6);
        translate([-usb_w / 2, 0, -1]) cube([usb_w, wall + 2, usb_z + 1]);
    }
}
module usb_counterbore() { translate([chg_x, bd / 2 - 1.4, usb_z]) rotate([-90, 0, 0]) linear_extrude(3) rrect(13, 7.5, 3); }
module m6_internal() {
    for (x = [-1, 1], y = [-1, 1]) translate([x * boss6[0], y * boss6[1], lid_t - 1]) {
        metric_thread(6, 1.0, m6_len + 1, clr = m6_clr, internal = true, fn = 48, spp = m6_spp, flank = m6_flank);
        translate([0, 0, 1]) nut_countersink(6, m6_clr, 0.8);
    }
}

module base() {
    difference() {
        union() {
            difference() {
                pod(bw, bd, bh, b_rc, r_bot = b_botr, r_top = b_tear, top_tear = true);
                translate([0, 0, -1]) pod(bw - 2 * wall, bd - 2 * wall, ceil_z + 1, b_rc - wall, r_top = 4, top_tear = true);
            }
            // M6 lid bosses
            for (x = [-1, 1], y = [-1, 1]) translate([x * boss6[0], y * boss6[1], lid_t]) cylinder(d = 12, h = ceil_z - lid_t + eps);
            // arm tenon bosses
            for (s = [-1, 1]) translate([s * arm_xc - 7, -11, ceil_z - 3.5]) cube([14, 22, 3.5 + eps]);
            // pot boss on the inner front wall
            translate([pot_x, -bd / 2 + wall - eps, pot_z]) rotate([-90, 0, 0]) cylinder(d = 15, h = pot_boss + eps);
            // hold-down ribs over the cells, finger over the BMS
            for (y = [cell_y - 15, cell_y + 15]) translate([-bw / 2 + wall, y - 1.5, cell_z + cell_d / 2 + 0.3]) cube([cell_xs[1] + cell_d / 2 + 2 - (-bw / 2 + wall), 3, ceil_z - (cell_z + cell_d / 2 + 0.3) + eps]);
            translate([bms_x, bms_y, lid_t + bms_rail + bms_t + 0.3]) cylinder(d = 6, h = ceil_z - (lid_t + bms_rail + bms_t + 0.3) + eps);
            // LED light-pipe guides over the charger's CR/OK LEDs (Ø1.75 clear filament)
            for (dx = [-led_dx, led_dx]) translate([chg_x + dx, chg_y1 - chg_l + led_from_end, chg_z + 1.6 + 2]) cylinder(d = 4.5, h = ceil_z - (chg_z + 3.6) + eps, $fn = 24);
        }
        // arm tenon slots + screw holes; wire hole in the right slot
        for (s = [-1, 1]) {
            translate([s * arm_xc - (tenon[0] + 0.3) / 2, -(tenon[1] + 0.3) / 2, bh - tenon[2] - 0.2]) cube([tenon[0] + 0.3, tenon[1] + 0.3, 10]);
            for (y = [-12, 12]) translate([s * arm_xc, y, ceil_z - 5]) cylinder(d = 3.4, h = 10, $fn = 20);
        }
        translate([arm_xc, 0, ceil_z - 5]) cylinder(d = 5, h = 10, $fn = 24);
        // pot: bushing hole + bottom notch + flush nut recess
        pot_notch(); nut_recess();
        // USB-C: opening + bottom notch + counterbore for the plug overmould
        usb_notch(); usb_counterbore();
        // light pipes
        for (dx = [-led_dx, led_dx]) translate([chg_x + dx, chg_y1 - chg_l + led_from_end, 0]) cylinder(d = 1.9, h = bh + 1, $fn = 16);
        m6_internal();
    }
}

/* =================== LID / ELECTRONICS TRAY (prints as is) =================== */
// 45 deg root chamfer under a wall footprint (2D child), built in 0.2 mm layer steps so it prints
// exactly as modelled; each step is offset by what the 45 deg line allows at its top (conservative).
root_r = 1.2;      // default root chamfer (memory fdm-fit-design-spec: fillet the root >= 0.5 x wall)
module root_chamfer(r = root_r, s = 0.2) {
    n = max(1, round(r / s));
    for (i = [0:n-1]) translate([0, 0, i * r / n - (i == 0 ? eps : 0)])
        linear_extrude(r / n + 2 * eps) offset(delta = r - (i + 1) * r / n) children();
}
// the pocket a rim leaves: full size above ri, shrunk near the floor by what the inner chamfer takes
module pocket_cut(h, ri, s = 0.2) {
    translate([0, 0, ri]) linear_extrude(h + 2) children();
    n = max(1, round(ri / s));
    for (i = [0:n-1]) translate([0, 0, i * ri / n - (i == 0 ? 1 : 0)])
        linear_extrude(ri / n + (i == 0 ? 1 : 0) + eps) offset(delta = -(ri - (i + 1) * ri / n)) children();
}
// pocket rim around a w x d board; ro = outside root chamfer, ri = inside one (keep it below the board:
// ri <= board bottom above the floor + clr, so the board edge never lands on it)
module rim(w, d, h, clr, open_back = false, ri = root_r, ro = root_r) {
    W = w + 2 * clr + 2.4; D = d + 2 * clr + 2.4;
    difference() {
        union() { linear_extrude(h) rrect(W, D, 1.5); root_chamfer(ro) rrect(W, D, 1.5); }
        if (ri > 0) pocket_cut(h, ri) rrect(w + 2 * clr, d + 2 * clr, 0.5);
        else translate([0, 0, -1]) linear_extrude(h + 2) rrect(w + 2 * clr, d + 2 * clr, 0.5);
        if (open_back) translate([-(w + 4) / 2, d / 2 - 1, -1]) cube([w + 4, 5 + ro, h + 2]);
        for (s = [-1, 1]) translate([s * (w / 2 + clr), 0, h]) cube([4, 10, 2.4], center = true);   // finger notches to lift the board out
    }
}
module lid() {
    difference() {
        union() {
            pod(bw - 2 * wall - 2 * slide_clr, bd - 2 * wall - 2 * slide_clr, lid_t, b_rc - wall - slide_clr, r_bot = 0.6, bot_tear = true);
            translate([0, 0, lid_t - eps]) {
                // cells: two saddles per cell + end stops
                for (cx = cell_xs, y = [cell_y - 22, cell_y + 22]) translate([cx, y, 0]) difference() {
                    union() { translate([-8, -3, 0]) cube([16, 6, cell_rise + 5]); root_chamfer() square([16, 6], center = true); }
                    translate([0, 4, cell_rise + cell_d / 2]) rotate([90, 0, 0]) cylinder(d = cell_d + 0.6, h = 8);
                }
                for (y = [cell_y - cell_len / 2 - 2.2, cell_y + cell_len / 2 + 0.6]) translate([cell_xs[0] - 9, y, 0]) {
                    cube([cell_xs[1] - cell_xs[0] + 18, 1.6, 6]);
                    root_chamfer(1.0) translate([0, 0]) square([cell_xs[1] - cell_xs[0] + 18, 1.6]);   // 1.0: the cell's rounded end clears it
                }
                // BMS: rails + rim
                translate([bms_x, bms_y, 0]) { rim(bms_l, bms_w, bms_rail + 2, loose_clr, ri = bms_rail - 0.2); for (y = [-5, 5]) translate([-bms_l / 2, y - 1, 0]) { cube([bms_l, 2, bms_rail]); root_chamfer(0.6) square([bms_l, 2]); } }
                // charger: posts + snug rim, open toward the USB wall
                translate([chg_x, chg_y1 - chg_l / 2, 0]) {
                    rim(chg_w, chg_l, chg_post + 2.4, snug_clr, open_back = true, ri = chg_post - 0.2);
                    for (x = [-1, 1], y = [-1, 1]) translate([x * (chg_w / 2 - 2), y * (chg_l / 2 - 4), 0]) {
                        cylinder(d = 3, h = chg_post, $fn = 16); cylinder(d1 = 3 + 2 * 0.8, d2 = 3, h = 0.8, $fn = 16); }
                }
                // MT3608: snug rim, sits on two edge rails (pins clear)
                translate([mt_x, mt_y1 - mt_l / 2, 0]) {
                    rim(mt_w, mt_l, 3.4, snug_clr, ri = 0.8);   // board sits 1.0 up on its rails
                    for (x = [-1, 1]) translate([x * (mt_w / 2 - 1), 0, 0]) { translate([0, 0, 0.5]) cube([2, mt_l - 10, 1], center = true); root_chamfer(0.4) square([2, mt_l - 10], center = true); }
                }
                // PWM board standoffs (board hangs on its pot nut in the front wall)
                for (x = [-1, 1], y = [0, 1]) translate([pwm_x + x * (pwm_w / 2 - 2.5), -bd / 2 + wall + pot_boss + 8 + y * 16, 0]) { cylinder(d = 5, h = pwm_stand, $fn = 20); cylinder(d1 = 5 + 2 * root_r, d2 = 5, h = root_r, $fn = 20); }
            }
            // filler tongues that close the bottom notches flush
            translate([pot_x - bush_d / 2 + snug_clr, -bd / 2, 0]) cube([bush_d - 2 * snug_clr, wall + pot_boss - 0.2, pot_z - bush_d / 2 - snug_clr]);   // ends 0.2 before the pot body
            translate([chg_x - usb_w / 2 + snug_clr, bd / 2 - wall - slide_clr - eps, 0]) cube([usb_w - 2 * snug_clr, wall + slide_clr + eps, usb_z - usb_hgt / 2 - snug_clr]);
        }
        nut_recess(); usb_counterbore();
        translate([pot_x, -bd / 2 - 1, pot_z]) rotate([-90, 0, 0]) cylinder(d = bush_d + 2 * snug_clr, h = 10);   // cradle under the bushing
        // M6 countersunk holes
        for (x = [-1, 1], y = [-1, 1]) translate([x * boss6[0], y * boss6[1], 0]) {
            translate([0, 0, -1]) cylinder(d = 6.6, h = lid_t + 2, $fn = 32);
            translate([0, 0, -eps]) cylinder(h = 2.9, r1 = 6.3, r2 = 3.3, $fn = 32);
        }
        // stick-on rubber feet recesses
        for (x = [-1, 1], y = [-1, 1]) translate([x * 38, y * 30, -eps]) cylinder(d = 10.4, h = 0.6, $fn = 40);
    }
}

/* =================== M6 LID SCREW (head down) =================== */
module screw_m6() {
    difference() {
        union() {
            cylinder(h = 2.7, r1 = 6.0, r2 = 3.3, $fn = 48);
            translate([0, 0, 2.7 - eps]) intersection() {
                metric_thread(6, 1.0, m6_len, clr = 0, fn = 48, spp = m6_spp);
                thread_chamfer_cutter(6, m6_len, c = 0.6);
            }
        }
        translate([0, 0, -eps]) linear_extrude(1.8) square([7, 1.4], center = true);   // flat-blade slot, stays inside the head cone
    }
}

/* =================== ASSEMBLY =================== */
axle_w = [0, 0, bh + axle_h];
module head_to_world(t = TILT) { translate(axle_w) rotate([t, 0, 0]) rotate([90, 0, 0]) translate([0, 0, -hdp / 2]) children(); }
module axle_in_head(s) {   // s = +1 right, -1 left: axle z -> head ±x, axle x -> head y, axle y -> head z
    translate([s * (wall_in + pocket_d), 0, hdp / 2])
        multmatrix([[0, 0, s, 0], [s, 0, 0, 0], [0, 1, 0, 0]]) translate([0, 0, -flange_t]) children();
}
module assembly() {
    paint([0.18, 0.19, 0.21]) base();
    paint([0.30, 0.31, 0.33]) lid();
    paint([0.18, 0.19, 0.21]) { translate([arm_x0, 0, bh]) arm(true); mirror([1, 0, 0]) translate([arm_x0, 0, bh]) arm(false); }
    head_to_world() {
        paint([0.93, 0.92, 0.89]) head();
        paint([0.95, 0.45, 0.12]) translate([0, 0, hdp]) mirror([0, 0, 1]) grill();
        paint([0.10, 0.10, 0.11]) translate([-fan_s / 2, -fan_s / 2, fan_z0]) difference() { cube([fan_s, fan_s, fan_t]); translate([fan_s / 2, fan_s / 2, -1]) cylinder(d = 57, h = fan_t + 2); }
        paint([0.93, 0.92, 0.89]) for (s = [-1, 1]) axle_in_head(s) axle();
    }
    paint([0.95, 0.45, 0.12]) for (s = [-1, 1]) translate([s * (arm_x0 + arm_t), 0, bh + axle_h]) rotate([0, s * 90, 0]) knob();
}

/* ---- viewer pieces: each in the assembled pose (world frame), bought parts as simple stand-ins ---- */
module b_fan() head_to_world() translate([0, 0, fan_z0 + fan_t / 2]) difference() {
    rrect3(fan_s, fan_s, fan_t, 3); cylinder(d = 57, h = fan_t + 2, center = true); }
module b_fan_hub() head_to_world() translate([0, 0, fan_z0]) { cylinder(d = 26, h = fan_t);
    for (a = [0:60:359]) rotate([0, 0, a]) translate([0, -1, 4]) rotate([18, 0, 0]) cube([28, 2, fan_t - 8]); }
module b_pad() head_to_world() translate([0, 0, hdp - plate_t - pad_t / 2]) rrect3(pad_s, pad_s, pad_t, 3);   // plate back face to fan face
module b_magnets() {
    head_to_world() for (x = [-1, 1], y = [-1, 1]) translate([x * mag_xy, y * mag_xy, hdp - plate_t - mag_h]) cylinder(d = 4, h = 2 * mag_h);
}
module b_cells() for (cx = cell_xs) translate([cx, cell_y, cell_z]) rotate([90, 0, 0]) cylinder(d = 18, h = 65, center = true);
module b_bms() translate([bms_x, bms_y, lid_t + bms_rail + 0.8]) rrect3(bms_l, bms_w, 1.6, 0.5);
module b_charger() translate([chg_x, chg_y1 - chg_l / 2, chg_z + 0.8]) { rrect3(chg_w, chg_l, 1.6, 0.5);
    translate([0, chg_l / 2 + usb_over - 3.65, usb_z - chg_z - 0.8]) rrect3(8.94, 7.3, 3.26, 1.2); }   // receptacle on the PCB, past its edge by usb_over
module b_mt3608() translate([mt_x, mt_y1 - mt_l / 2, lid_t + 1 + 0.8]) { rrect3(mt_w, mt_l, 1.6, 0.5);
    translate([0, 4, 3]) cube([10, 10, 4.5], center = true); }
module b_pwm() { translate([pwm_x, -bd / 2 + wall + pot_boss + 16, lid_t + pwm_stand + 0.8]) rrect3(pwm_w, pwm_l, 1.6, 0.5);
    translate([pot_x, -bd / 2 + wall + pot_boss + 9, pot_z]) rotate([90, 0, 0]) { cylinder(d = 16, h = 9); cylinder(d = 7, h = 16); } }   // body against the pot boss, bushing through the wall
module b_pwm_knob() translate([pot_x, -bd / 2 - 0.2, pot_z]) rotate([90, 0, 0]) cylinder(d = 20, h = 12);
module b_wires() color("red") let($fn = 10) {
    // fan lead: down the right arm channel into the base, on to the PWM board
    hull() { translate([arm_x0 + slot_x0 + 1.3, 0, bh + axle_h - 8]) sphere(d = 2.5); translate([arm_x0 + slot_x0 + 1.3, 0, bh - 2]) sphere(d = 2.5); }
    hull() { translate([arm_x0 + slot_x0 + 1.3, 0, bh - 2]) sphere(d = 2.5); translate([arm_xc - 6, 0, bh - 6]) sphere(d = 2.5); }
    hull() { translate([arm_xc - 6, 0, bh - 6]) sphere(d = 2.5); translate([pwm_x, -bd / 2 + 30, lid_t + 9]) sphere(d = 2.5); }
    // pack to BMS, BMS to charger, charger to MT3608, MT3608 to PWM
    hull() { translate([cell_xs[1], cell_y - 34, cell_z]) sphere(d = 2); translate([bms_x, bms_y + 9, lid_t + 6]) sphere(d = 2); }
    hull() { translate([bms_x + 20, bms_y, lid_t + 6]) sphere(d = 2); translate([chg_x, chg_y1 - chg_l, lid_t + 6]) sphere(d = 2); }
    hull() { translate([chg_x + 9, chg_y1 - 20, lid_t + 6]) sphere(d = 2); translate([mt_x - 8, mt_y1 - 10, lid_t + 7]) sphere(d = 2); }
    hull() { translate([mt_x, mt_y1 - mt_l, lid_t + 7]) sphere(d = 2); translate([pwm_x + 4, -bd / 2 + wall + 30, lid_t + 9]) sphere(d = 2); }
}
module rrect3(w, d, h, r) translate([0, 0, -h / 2]) linear_extrude(h) rrect(w, d, r);

if (PART == "asm_base")   base();
if (PART == "asm_lid")    lid();
if (PART == "asm_arm_r")  translate([arm_x0, 0, bh]) arm(true);
if (PART == "asm_wire_cover") translate([arm_x0, 0, bh]) wire_cover_asm();
if (PART == "asm_arm_l")  mirror([1, 0, 0]) translate([arm_x0, 0, bh]) arm(false);
if (PART == "asm_head")   head_to_world() head();
if (PART == "asm_grill")  head_to_world() translate([0, 0, hdp]) mirror([0, 0, 1]) grill();
if (PART == "asm_axles")  head_to_world() for (s = [-1, 1]) axle_in_head(s) axle();
if (PART == "asm_knobs")  for (s = [-1, 1]) translate([s * (arm_x0 + arm_t), 0, bh + axle_h]) rotate([0, s * 90, 0]) knob();
if (PART == "asm_screws") for (x = [-1, 1], y = [-1, 1]) translate([x * boss6[0], y * boss6[1], 0]) screw_m6();   // head flush in the lid countersink
if (PART == "asm_b_fan") b_fan();
if (PART == "asm_b_fan_hub") b_fan_hub();
if (PART == "asm_b_pad") b_pad();
if (PART == "asm_b_magnets") b_magnets();
if (PART == "asm_b_cells") b_cells();
if (PART == "asm_b_bms") b_bms();
if (PART == "asm_b_charger") b_charger();
if (PART == "asm_b_mt3608") b_mt3608();
if (PART == "asm_b_pwm") b_pwm();
if (PART == "asm_b_pwm_knob") b_pwm_knob();
if (PART == "asm_wires") b_wires();

/* =================== PART SELECTOR (print orientation) =================== */
if (PART == "head")     head();
if (PART == "grill")    grill();
if (PART == "axle")     axle();
if (PART == "knob")     knob();
if (PART == "arm_r")    translate([0, 0, arm_t]) rotate([0, 90, 0]) arm(true);
if (PART == "wire_cover") wire_cover();
if (PART == "wire_cover_test") wire_cover_test();
if (PART == "arm_l")    translate([0, 0, arm_t]) rotate([0, -90, 0]) mirror([1, 0, 0]) arm(false);
if (PART == "base")     translate([0, 0, bh]) rotate([180, 0, 0]) base();   // top on the bed
if (PART == "lid")      lid();
if (PART == "screw")    screw_m6();
if (PART == "assembly") assembly();
