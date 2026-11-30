#!/usr/bin/env python3
"""Install-path and hook-freedom tests (the asm checks only see the final pose).

push_on <part>: the part is pressed straight on along -z, so every board-mounted
    reference part (except the PCB itself, which the hooks flex past) sweeps
    toward -z through the part. That swept volume must not touch it.
lips <part>: the face keeps 0.8 of solid between the USB opening and the outer chamfer.
roots <part>: everything rising from the face plate (posts, window frame, walls) has a
    chamfered root: probes beside each root must be fully filled (nothing left over).
slits <part>: the slits that free each hook beam must stay empty all the way
    up to the skin, or a beam is fused short and stiffer than hook_strain() says.
Usage: python3 test_assembly.py push_on bezel | slits fit_frame ..."""
import os, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__))
INC = 'include <{0}/params.scad>\ninclude <{0}/board.scad>\ninclude <{0}/bezel.scad>\n'.format(here)

PROBES = {
    # each hw solid swept from its final pose down past the UPS face
    "push_on": """module sw() hull() { children(); translate([0,0,-60]) children(); }
intersection() {{ {part}();
  union() {{ sw() hw_usb(); sw() hw_lcd();
    for (s = [screw_l, screw_r]) sw() translate([s[0], -s[1], 0]) cylinder(d = s[2], h = screw_head_h);
    for (b = [pin_top, pin_bot]) sw() bx(b[0], b[1], b[2], b[3], 0, 1.0); }} }}""",
    # thin probes just beside each root (posts, window frame, walls) 0.2-0.4 below the skin:
    # a chamfer/fillet there fills them; a bare 90 deg corner leaves them empty
    "roots": """module ring(p) translate([p[0], -p[1], face_z - skin - 0.3]) difference() {{   // flares >= 0.9 fill it
  cylinder(r = post_d/2 + 0.6, h = 0.2); translate([0,0,-1]) cylinder(r = post_d/2 + 0.2, h = 2); }}
module probes() {{
  if ("{part}" == "bezel") {{   // the fit frame has no posts or window frame
    for (p = posts) ring(p);
    // just outside the window frame's left edge, mid-height, scaled to its skirt
    // (a frame shorter than frame_ch gets a skirt as tall as itself). Not the top or bottom
    // edge: those sit within reach of the wall chamfer, which would fill the probe anyway.
    let(ch = min(frame_ch, face_z - skin - lcd_box[4] - win_gap))
    bx(wf_box()[0] - 0.5*ch, wf_box()[0] - 0.2*ch, 10, 20, face_z - skin - 0.4*ch, face_z - skin - 0.2*ch); }}
  // just inside the cavity's top wall, between hooks and USB
  bx(55, 65, -clr + 0.2, -clr + 0.6, face_z - skin - 0.4, face_z - skin - 0.2); }}
difference() {{ probes(); {part}(); }}""",
    # the face must keep 0.8 of solid between the USB opening and the outer face chamfer at every side,
    # over the first layers printed on the bed (no knife edge where a lead-in meets the chamfer)
    "lips": """module lip(x0, x1, d0, d1) bx(x0, x1, d0, d1, face_z - 0.2, face_z - 0.05);
difference() {{ union() {{
  lip(usb_box[0], usb_box[1], D0 + face_ch, D0 + face_ch + 0.8);   // above the USB
  lip(usb_box[0], usb_box[1], D1 - face_ch - 0.8, D1 - face_ch);   // below it (the bezel's bottom wall)
  lip(X0 + face_ch, X0 + face_ch + 0.8, max(usb_box[2], D0 + r_out), usb_box[3]);   // left of it (below the rounded corner)
  }}
  {part}(); }}""",
    # slit volumes below the beam roots (the round reliefs above them are allowed to meet solid)
    "slits": "intersection() {{ {part}(); hook_slits(); translate([-50,-80,zf()-2]) cube([200,160,face_z-skin-0.05-zf()+2]); }}",
}

def volume(stl):
    import struct
    if not os.path.exists(stl): return 0.0
    data = open(stl, "rb").read()
    tris = []
    if data[:5] == b"solid":
        cur = []
        for line in data.decode().splitlines():
            p = line.split()
            if p and p[0] == "vertex":
                cur.append(tuple(map(float, p[1:])));
                if len(cur) == 3: tris.append(cur); cur = []
    v = 0.0
    for a, b, c in tris:
        v += (a[0]*(b[1]*c[2]-b[2]*c[1]) - a[1]*(b[0]*c[2]-b[2]*c[0]) + a[2]*(b[0]*c[1]-b[1]*c[0])) / 6
    return abs(v)

def run(test, part):
    with tempfile.TemporaryDirectory() as t:
        scad, stl = os.path.join(t, "p.scad"), os.path.join(t, "p.stl")
        open(scad, "w").write(INC + PROBES[test].replace("{part}", part).replace("{{", "{").replace("}}", "}") + "\n")
        r = subprocess.run(["openscad", "-o", stl, scad], capture_output=True, text=True)
        if r.returncode and "empty" not in r.stderr.lower() or "unknown module" in r.stderr.lower():
            sys.exit("openscad failed:\n" + r.stderr[-800:])
        return volume(stl)

if __name__ == "__main__":
    args = sys.argv[1:] or ["push_on", "bezel", "push_on", "fit_frame", "slits", "bezel", "slits", "fit_frame", "roots", "bezel", "roots", "fit_frame", "lips", "bezel", "lips", "fit_frame"]
    bad = 0
    for test, part in zip(args[::2], args[1::2]):
        v = run(test, part)
        ok = v < 0.01
        bad += not ok
        print("%-8s %-10s %s (%.2f mm3)" % (test, part, "ok" if ok else "FAIL", v))
    sys.exit(1 if bad else 0)
