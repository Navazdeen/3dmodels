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
pads     = [77, 87.5, 0, 2.2];              // wire pads (wires leave from the back)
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

// ---- bezel ----
clr      = 0.3;      // board edge to cavity wall
wall     = 1.6;
wall_r   = 2.2;      // right end wall: thicker so the screw-head pocket keeps about 0.95 of wall outside it
skin     = 2.0;
face_z   = 13.5;     // outer face above the PCB front (USB stack ends 0.5 inside it)
r_out    = 4.0;      // plan-view corner radius
r_cav    = 1.0;      // cavity corner radius (largest that still clears the sharp PCB corner)
face_ch  = 1.2;      // 45 deg chamfer on the face edge
win_clr  = 0.25;     // window opening beyond the lit glass, at the LCD
win_gap  = 0.5;      // window frame stands this far in front of the LCD
win_flare = [2.6, 2.6, 3.0, 1.6];  // left, right, top, bottom: widening from frame land to face (top ~40 deg, for reading from above)
win_land = 0.8;      // straight section at the window's inner edge (no knife edge)
digit_d  = 6.5;      // top of the digits, down from the PCB top edge
usb_clr  = 0.4;
usb_lead = [0.8, 1.0];   // lead-in chamfer: width, depth (under 45 deg for face-down printing)
hook     = [0.8, 6.0, 0.6, 0.1];   // catch behind the PCB, beam width, slit width, clearance behind the PCB
catch_tip = 0.5;     // square face at the catch tip (no knife edge)
release_ang = 30;    // release face on each catch: the bezel pulls off without breaking a hook
slit_relief = 1.4;   // round end on each slit at the beam root (no sharp notch across the layers)
hook_x_top = [25, 42];
hook_x_bot = [25, 80];
post_d   = 3.5;
post_ch  = 1.5;      // 45 deg flare at each post root (on the face plate)
frame_ch = 1.0;      // 45 deg skirt where the window frame meets the face plate
wall_ch  = 1.0;      // 45 deg chamfer in the inside corner between walls and face plate
posts    = [[2.4, 24.0], [27.0, 24.0], [29.5, 3.4], [86.0, 25.6]];  // bare board spots (x, d)
rib      = [0.4, 0.0];   // rib width, interference with the board end edge (0 = nominal touch)
rib_d    = [14, 20];     // left rib d, right rib d
notch    = [10, 0.8, 2.0];  // pry notch: width, depth into the wall, height from the back

function bezel_outer() = [pcb[0] + 2*clr + wall + wall_r, pcb[1] + 2*(clr+wall), face_z - zf()];
function hook_len()    = face_z - skin - wall_ch - zf();   // free beam: UPS face up to the root chamfer
function hook_strain() = round(1.5 * wall * hook[0] / pow(hook_len(), 2) * 1000) / 10;   // tip deflects hook[0] to pass the PCB edge
function free_above()  = clr + wall + hook[0];   // top wall + its outward travel, above the PCB top edge
function sight_margin() = let(zw = lcd_box[4] + win_gap,
    edge_at_face = view_box[2] - win_clr - win_flare[2],         // window top edge at the face (d)
    edge_at_frame = view_box[2] - win_clr,
    line_at_face  = digit_d - (face_z - lcd_box[4]),              // 45 deg line from the digit top
    line_at_frame = digit_d - (zw + win_land - lcd_box[4]))
  min(line_at_face - edge_at_face, line_at_frame - edge_at_frame);

// ---- fit frame (print first) ----
fit_rim  = 3.0;      // face left around the inside of the walls
fit_show = [0, 40, 0];   // where the assembly view places it (beside the bezel, not on the board)
