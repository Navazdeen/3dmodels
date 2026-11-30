// UPS charge-indicator bezel — every number lives here.
// Board numbers are photo estimates (ruler, about ±2 mm): caliper them or adjust after the fit frame.
// Board coordinates: x from the PCB's left edge, "d" = distance DOWN from its top edge, z out of the board.
$fn = 48;

// ---- board (photo estimates) ----
pcb      = [88.2, 28.3, 1.6];       // width, height, thickness
gap_back = 1.5;                     // PCB back to UPS face
usb_box  = [4.4, 19.6, 1.8, 17.4, 13.0];   // x0, x1, d0, d1, height above PCB front
lcd_box  = [32.4, 81.6, 5.0, 26.0, 9.0];   // LCD + backlight block
view_box = [39.2, 81.6, 5.0, 25.8];        // lit glass you read
pin_top  = [50, 72, 0.5, 3.5];             // LCD pin rows (x0, x1, d0, d1)
pin_bot  = [50, 72, 26.5, 28.3];
usb_legs = [3.0, 21.0, 1.0, 18.5];         // USB through-hole legs/tabs behind the board
pads     = [77, 88.2, 0, 2.2];             // wire pads (wires leave from the back)
screw_l  = [26.4, 9.8, 7.6];               // x, d, head Ø
screw_r  = [85.6, 7.8, 7.5];
screw_head_h = 2.0;
leg_depth = 1.2;                    // legs/pins/solder below the PCB back

// ---- UPS face (reference slab) ----
face_margin = [6, 8, 6, 10];        // left, right, top, bottom around the PCB

// helpers
function zb() = -pcb[2];            // PCB back face z
function zf() = -pcb[2] - gap_back; // UPS face z
module bx(x0, x1, d0, d1, z0, z1) translate([x0, -d1, z0]) cube([x1 - x0, d1 - d0, z1 - z0]);
