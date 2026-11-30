// Snap-on bezel and its fit frame. Printed face down, no supports.
X0 = -clr - wall;  X1 = pcb[0] + clr + wall;  D0 = -clr - wall;  D1 = pcb[1] + clr + wall;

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
  k = (face_z + 0.1 - (zw - 0.1)) / (face_z - zw);   // extend a hair past both faces
  f = win_flare * k;
  frustum(a, [a[0] - f[0], a[1] + f[1], a[2] - f[2], a[3] + f[3]], zw - 0.1, face_z + 0.1);
}

// solid frame around the window, from the skin down to win_gap in front of the LCD;
// it covers the flared opening's full footprint plus 1.2 so no gap shows beside the window
module window_frame() {
  zw = lcd_box[4] + win_gap;
  a = [view_box[0] - win_clr - win_flare[0], view_box[1] + win_clr + win_flare[1],
       view_box[2] - win_clr - win_flare[2], view_box[3] + win_clr + win_flare[3]];
  intersection() {
    bx(a[0] - 1.2, a[1] + 1.2, a[2] - 1.2, a[3] + 1.2, zw, face_z - skin + 0.01);
    cavity();
  }
}

module usb_cut() {
  a = [usb_box[0] - usb_clr, usb_box[1] + usb_clr, usb_box[2] - usb_clr, usb_box[3] + usb_clr];
  bx(a[0], a[1], a[2], a[3], face_z - skin - 1, face_z + 1);
  frustum(a, [a[0] - usb_lead - 0.1, a[1] + usb_lead + 0.1, a[2] - usb_lead - 0.1, a[3] + usb_lead + 0.1], face_z - usb_lead, face_z + 0.1);
}

// slits that free the hook beams from the wall, up to the skin
module hook_slits() for (h = [for (x = hook_x_top) [x, 0], for (x = hook_x_bot) [x, 1]]) {
  x = h[0];  bot = h[1] == 1;
  dA = bot ? pcb[1] + clr - 0.5 : D0 - 1;  dB = bot ? D1 + 1 : -clr + 0.5;
  for (sx = [x - hook[1]/2 - hook[2], x + hook[1]/2]) bx(sx, sx + hook[2], dA, dB, zf() - 1, face_z - skin);
}

// catch: flat top 0.1 behind the PCB back, 45 deg ramp toward the UPS face
module hook_catches() for (h = [for (x = hook_x_top) [x, 0], for (x = hook_x_bot) [x, 1]]) {
  x = h[0];  bot = h[1] == 1;
  reach = hook[0] + clr;  ztop = zb() - hook[3];
  w = (bot ? pcb[1] + clr : -clr);          // wall's inner face (d)
  s = bot ? -1 : 1;                          // inward direction in d
  translate([x - hook[1]/2, 0, 0]) rotate([90, 0, 90]) linear_extrude(hook[1])
    polygon([[-w, ztop], [-(w + s*reach), ztop], [-(w + s*reach), ztop - 0.15], [-w, ztop - 0.15 - reach]]);
}

module posts() for (p = posts) translate([p[0], -p[1], 0]) cylinder(d = post_d, h = face_z - skin + 0.01);

module ribs() {
  bx(-clr - 0.01, rib[1], rib_d[0] - rib[0]/2, rib_d[0] + rib[0]/2, zb(), 2);
  bx(pcb[0] - rib[1], pcb[0] + clr + 0.01, rib_d[1] - rib[0]/2, rib_d[1] + rib[0]/2, zb(), 2);
}

module screw_pocket() translate([screw_r[0], -screw_r[1], -0.6]) cylinder(d = screw_r[2] + 2*0.4, h = screw_head_h + 1.0);

module pry_notch() bx(pcb[0]/2 - notch[0]/2, pcb[0]/2 + notch[0]/2, D1 - notch[1], D1 + 1, zf() - 1, zf() + notch[2]);

module bezel_body() difference() { outer_body(); cavity(); }

module bezel() difference() {
  union() {
    difference() { bezel_body(); hook_slits(); }
    window_frame();
    posts();
    ribs();
    hook_catches();
  }
  window_cut();
  usb_cut();
  screw_pocket();
  pry_notch();
}
