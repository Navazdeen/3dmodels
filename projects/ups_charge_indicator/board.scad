// Reference board, its parts, the two existing screws and the UPS face. Not printed.
module hw_ups_face()
  bx(-face_margin[0], pcb[0] + face_margin[1], -face_margin[2], pcb[1] + face_margin[3], zf() - 4, zf());
module hw_pcb() bx(0, pcb[0], 0, pcb[1], zb(), 0);
module hw_usb() bx(usb_box[0], usb_box[1], usb_box[2], usb_box[3], 0, usb_box[4]);
module hw_lcd() bx(lcd_box[0], lcd_box[1], lcd_box[2], lcd_box[3], 0, lcd_box[4]);
module hw_screws() for (s = [screw_l, screw_r]) translate([s[0], -s[1], 0])
  cylinder(d = s[2], h = screw_head_h);   // heads only: the shanks run in their own holes
module hw_pins() {
  for (b = [pin_top, pin_bot, usb_legs, pads]) bx(b[0], b[1], b[2], b[3], zb() - leg_depth, zb());
  for (b = [pin_top, pin_bot]) bx(b[0], b[1], b[2], b[3], 0, 1.0);  // solder joints on the front
}
