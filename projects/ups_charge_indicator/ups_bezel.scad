// UPS charge-indicator bezel v1.0 — assembly. Tables read by common/skills/openscad/scripts/asm.py
// Origin: PCB top-left corner on its front face. x right, -y down the board, z out of the board.
include <params.scad>
include <board.scad>
include <bezel.scad>

part = "all";
parts = [
  ["bezel","Bezel (snap-on front casing)","PLA",[0,0,25],"#24282c","print=x180"],
  ["fit_frame","Fit frame (print first)","PLA shown beside the bezel; same walls and hooks",[0,0,25],"#d9641e","print=x180"],
  ["hw_face","UPS front face (reference)","",[0,0,-20],"#2a2d31"],
  ["hw_pcb","Display/USB board (reference)","",[0,0,-8],"#1f7a4a"],
  ["hw_usb","Stacked USB-A (reference)","",[0,0,8],"#b8bec4"],
  ["hw_lcd","LCD + backlight (reference)","",[0,0,8],"#5b8def"],
  ["hw_screws","Board screws (existing, reference)","",[0,0,8],"#c0c4c8","pieces=2"],
  ["hw_pins","Legs, pins and wire pads behind/at the board (keep-out)","",[0,0,-8],"#d4a017"]
];
checks = [ ["hw_usb","hw_pcb","touch"], ["hw_lcd","hw_pcb","touch"], ["hw_screws","hw_pcb","touch"], ["hw_pcb","hw_face",">=",gap_back-0.01],
  ["bezel","hw_usb",">=",0.3], ["bezel","hw_lcd",">=",0.3], ["bezel","hw_screws",">=",0.3], ["bezel","hw_pins",">=",0.3],
  ["bezel","hw_pcb",">=",-0.15], ["bezel","hw_pcb","<=",0], ["bezel","hw_face",">=",0], ["bezel","hw_face","<=",0.01] ];
report = [ ["pcb", pcb], ["gap behind board", gap_back], ["bezel outer", bezel_outer()], ["hook strain % (PLA ok < 1.5)", hook_strain()], ["free height needed above board", free_above()], ["45 deg sight-line margin, top digits", sight_margin()] ];
assert(hook_strain() < 1.5, "hook strain over 1.5 % (PLA)");
assert(sight_margin() >= 0, "window top edge hides the top digits when read from 45 deg above");
assert(max(win_flare) < face_z - (lcd_box[4] + win_gap + win_land), "window flare steeper than 45 deg: overhang when printed face down");
module pick(n){ if(part=="all"||part==n) children(); }
pick("bezel") bezel();
pick("fit_frame") translate(fit_show) fit_frame();
pick("hw_face") hw_ups_face();
pick("hw_pcb") hw_pcb();
pick("hw_usb") hw_usb();
pick("hw_lcd") hw_lcd();
pick("hw_screws") hw_screws();
pick("hw_pins") hw_pins();
