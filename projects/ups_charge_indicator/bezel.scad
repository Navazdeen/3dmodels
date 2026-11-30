// Snap-on bezel and its fit frame. Printed face down, no supports.
X0 = -clr - wall;  X1 = pcb[0] + clr + wall_r;  D0 = -clr - wall;  D1 = pcb[1] + clr + wall;

module rrect(x0, x1, d0, d1, r, z0, z1)
  translate([0, 0, z0]) linear_extrude(z1 - z0)
    offset(r) offset(-r) translate([x0, -d1]) square([x1 - x0, d1 - d0]);

// frustum between two (x0,x1,d0,d1) rectangles at z0 and z1
module frustum(a, b, z0, z1) hull() {
  bx(a[0], a[1], a[2], a[3], z0, z0 + 0.01);
  bx(b[0], b[1], b[2], b[3], z1 - 0.01, z1);
}

module outer_body() hull() {
  rrect(X0, X1, D0, D1, r_out, zf(), face_z - face_ch);
  rrect(X0 + face_ch, X1 - face_ch, D0 + face_ch, D1 - face_ch, r_out - face_ch, face_z - 0.01, face_z);
}

module cavity() rrect(-clr, pcb[0] + clr, -clr, pcb[1] + clr, r_cav, zf() - 1, face_z - skin);

module window_cut() {
  zw = lcd_box[4] + win_gap;
  a = [view_box[0] - win_clr, view_box[1] + win_clr, view_box[2] - win_clr, view_box[3] + win_clr];
  zl = zw + win_land;
  k = (face_z + 0.1 - zl) / (face_z - zl);            // extend a hair past the face
  f = win_flare * k;
  bx(a[0], a[1], a[2], a[3], zw - 0.1, zl + 0.01);
  frustum(a, [a[0] - f[0], a[1] + f[1], a[2] - f[2], a[3] + f[3]], zl, face_z + 0.1);
}

// solid frame around the window, from the skin down to win_gap in front of the LCD;
// it covers the flared opening's full footprint plus 1.2 so no gap shows beside the window
function wf_box() = [view_box[0] - win_clr - win_flare[0] - 1.2, view_box[1] + win_clr + win_flare[1] + 1.2,
                      view_box[2] - win_clr - win_flare[2] - 1.2, view_box[3] + win_clr + win_flare[3] + 1.2];
module window_frame() {
  zw = lcd_box[4] + win_gap;  b = wf_box();  zs = face_z - skin;
  ch = min(frame_ch, zs - zw);   // a short frame gets a skirt no taller than itself (never reaches the LCD)
  intersection() {
    union() {
      bx(b[0], b[1], b[2], b[3], zw, zs + 0.01);
      // 45 deg skirt where the frame meets the face plate
      frustum(b, [b[0] - ch, b[1] + ch, b[2] - ch, b[3] + ch], zs - ch, zs + 0.01);
    }
    cavity();
  }
}

// 45 deg chamfer in the inside corner where the walls meet the face plate
module wall_chamfer() {
  zs = face_z - skin;
  difference() {
    rrect(-clr, pcb[0] + clr, -clr, pcb[1] + clr, r_cav, zs - wall_ch, zs + 0.01);
    hull() {
      rrect(-clr, pcb[0] + clr, -clr, pcb[1] + clr, r_cav, zs - wall_ch - 0.01, zs - wall_ch);
      rrect(-clr + wall_ch, pcb[0] + clr - wall_ch, -clr + wall_ch, pcb[1] + clr - wall_ch, max(r_cav - wall_ch, 0.01), zs + 0.01, zs + 0.02);
    }
  }
}

module usb_cut() {
  a = [usb_box[0] - usb_clr, usb_box[1] + usb_clr, usb_box[2] - usb_clr, usb_box[3] + usb_clr];
  bx(a[0], a[1], a[2], a[3], face_z - skin - 1, face_z + 1);
  // lead-in on each side, cut back where it would leave less than 0.8 of face before the outer chamfer
  room = [a[0] - (X0 + face_ch) - 0.8, (X1 - face_ch) - a[1] - 0.8, a[2] - (D0 + face_ch) - 0.8, (D1 - face_ch) - a[3] - 0.8];
  k = (usb_lead[1] + 0.1) / usb_lead[1];                  // same slope, a hair past the face
  e = [for (r = room) max(0, min(usb_lead[0], r)) * k];
  frustum(a, [a[0] - e[0], a[1] + e[1], a[2] - e[2], a[3] + e[3]], face_z - usb_lead[1], face_z + 0.1);
}

// slits that free the hook beams from the wall, up to the skin
module hook_slits() for (h = [for (x = hook_x_top) [x, 0], for (x = hook_x_bot) [x, 1]]) {
  x = h[0];  bot = h[1] == 1;
  dA = bot ? pcb[1] + clr - wall_ch - 0.2 : D0 - 1;  dB = bot ? D1 + 1 : -clr + wall_ch + 0.2;   // just past the root chamfer
  for (sx = [x - hook[1]/2 - hook[2], x + hook[1]/2]) {
    bx(sx, sx + hook[2], dA, dB, zf() - 1, face_z - skin);
    translate([sx + hook[2]/2, -dB, face_z - skin]) rotate([-90, 0, 0]) cylinder(d = slit_relief, h = dB - dA, $fn = 24);
  }
}

// catch: flat seat 0.1 behind the PCB back out to just past the PCB edge, then a release face
// (pulling the bezel off cams the hooks outward instead of snapping them), square tip,
// entry ramp down to the wall end at the UPS face
module hook_catches() for (h = [for (x = hook_x_top) [x, 0], for (x = hook_x_bot) [x, 1]]) {
  x = h[0];  bot = h[1] == 1;
  reach = hook[0] + clr;  ztop = zb() - hook[3];
  w = (bot ? pcb[1] + clr : -clr);          // wall's inner face (d)
  s = bot ? -1 : 1;                          // inward direction in d
  translate([x - hook[1]/2, 0, 0]) rotate([90, 0, 90]) linear_extrude(hook[1])
    let(seat = clr + 0.1, drop = (reach - seat) * tan(release_ang))
    polygon([[-w, ztop], [-(w + s*seat), ztop], [-(w + s*reach), ztop - drop], [-(w + s*reach), ztop - drop - catch_tip], [-w, zf() + 0.01]]);
}

module posts() for (p = posts) let(ch = len(p) > 2 ? p[2] : post_ch) translate([p[0], -p[1], 0]) {
  cylinder(d = post_d, h = face_z - skin + 0.01);
  // 45 deg flare at the root, on the face plate
  translate([0, 0, face_z - skin - ch]) cylinder(d1 = post_d, d2 = post_d + 2*ch, h = ch + 0.01);
}

module ribs() {
  bx(-clr - 0.01, rib[1], rib_d[0] - rib[0]/2, rib_d[0] + rib[0]/2, zb(), 2);
  bx(pcb[0] - rib[1], pcb[0] + clr + 0.01, rib_d[1] - rib[0]/2, rib_d[1] + rib[0]/2, zb(), 2);
}

// open to the back: the head (and the spring behind it) slide in as the bezel is pressed on
module screw_pocket() translate([screw_r[0], -screw_r[1], zf() - 1]) cylinder(d = screw_r[2] + 2*0.4, h = -zf() + 1 + screw_head_h + 0.4);

module pry_notch() bx(pcb[0]/2 - notch[0]/2, pcb[0]/2 + notch[0]/2, D1 - notch[1], D1 + 1, zf() - 1, zf() + notch[2]);

module bezel_body() difference() { outer_body(); cavity(); }

module bezel() difference() {
  union() {
    bezel_body();
    wall_chamfer();
    window_frame();
    posts();
    ribs();
    hook_catches();
  }
  hook_slits();
  window_cut();
  usb_cut();
  screw_pocket();
  pry_notch();
}

// Fit frame: the bezel's walls, hooks, ribs, screw pocket and pry notch at full height,
// held together by a fit_rim-wide strip of face (with the USB opening). No window or posts.
module fit_frame() difference() {
  union() {
    bezel_body();
    wall_chamfer();
    ribs();
    hook_catches();
  }
  rrect(-clr + fit_rim, pcb[0] + clr - fit_rim, -clr + fit_rim, pcb[1] + clr - fit_rim, r_cav, 0, face_z + 1);
  hook_slits();
  usb_cut();          // the rim would otherwise sit on top of the USB stack
  screw_pocket();
  pry_notch();
}
