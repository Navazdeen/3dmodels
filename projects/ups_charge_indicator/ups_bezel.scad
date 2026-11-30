// UPS charge-indicator bezel v1.0 — assembly. Tables read by common/skills/openscad/scripts/asm.py
// Origin: PCB top-left corner on its front face. x right, -y down the board, z out of the board.
include <params.scad>
include <board.scad>

part = "all";
parts = [
  ["hw_face","UPS front face (reference)","",[0,0,-20],"#2a2d31"],
  ["hw_pcb","Display/USB board (reference)","",[0,0,-8],"#1f7a4a"],
  ["hw_usb","Stacked USB-A (reference)","",[0,0,8],"#b8bec4"],
  ["hw_lcd","LCD + backlight (reference)","",[0,0,8],"#5b8def"],
  ["hw_screws","Board screws (existing, reference)","",[0,0,8],"#c0c4c8","pieces=2"],
  ["hw_pins","Legs, pins and wire pads behind/at the board (keep-out)","",[0,0,-8],"#d4a017"]
];
checks = [ ["hw_usb","hw_pcb","touch"], ["hw_lcd","hw_pcb","touch"], ["hw_screws","hw_pcb","touch"], ["hw_pcb","hw_face",">=",gap_back-0.01] ];
report = [ ["pcb", pcb], ["gap behind board", gap_back] ];
module pick(n){ if(part=="all"||part==n) children(); }
pick("hw_face") hw_ups_face();
pick("hw_pcb") hw_pcb();
pick("hw_usb") hw_usb();
pick("hw_lcd") hw_lcd();
pick("hw_screws") hw_screws();
pick("hw_pins") hw_pins();
