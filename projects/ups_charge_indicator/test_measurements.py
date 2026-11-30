#!/usr/bin/env python3
"""params.scad must carry the owner's caliper measurements (measured/measurements/board.json,
saved from the measure.html page). Only the values marked measured are compared.
Usage: python3 test_measurements.py"""
import json, os, re, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__))

# measurement key -> OpenSCAD expression in params.scad
MAP = {
    "board.w": "pcb[0]", "board.h": "pcb[1]", "board.t": "pcb[2]", "back.gap": "gap_back",
    "usb.x0": "usb_box[0]", "usb.x1": "usb_box[1]", "usb.y0": "usb_box[2]", "usb.y1": "usb_box[3]", "usb.h": "usb_box[4]",
    "lcd.x0": "lcd_box[0]", "lcd.x1": "lcd_box[1]", "lcd.y0": "lcd_box[2]", "lcd.y1": "lcd_box[3]", "lcd.h": "lcd_box[4]",
    "glass.x0": "view_box[0]", "glass.x1": "view_box[1]", "glass.y0": "view_box[2]",
    # glass.y1 is deliberately not compared: the measured span includes the LCD's pin strip,
    # and view_box[3] stops above it so the window hides the strip (see README)
    "screwL.x": "screw_l[0]", "screwL.y": "screw_l[1]", "screwL.d": "screw_l[2]",
    "screwR.x": "screw_r[0]", "screwR.y": "screw_r[1]", "screwR.d": "screw_r[2]",
    "screwL.h": "screw_head_h", "screwR.h": "screw_head_h",
}

def scad_values(exprs):
    with tempfile.TemporaryDirectory() as t:
        f = os.path.join(t, "e.scad")
        open(f, "w").write("include <%s/params.scad>\n" % here + "".join('echo("V", %s);\n' % e for e in exprs))
        r = subprocess.run(["openscad", "-o", os.path.join(t, "e.echo"), f], capture_output=True, text=True)
        out = open(os.path.join(t, "e.echo")).read() if os.path.exists(os.path.join(t, "e.echo")) else r.stderr
    return [float(v) for v in re.findall(r'ECHO: "V", ([-0-9.e]+)', out)]

if __name__ == "__main__":
    m = json.load(open(os.path.join(here, "measured/measurements/board.json")))
    data = m.get("data", m)
    keys = [k for k in data["measured"] if k in MAP]
    got = scad_values([MAP[k] for k in keys])
    bad = 0
    for k, g in zip(keys, got):
        want = data["values"][k]
        ok = abs(g - want) < 0.001
        bad += not ok
        print("%-10s %-14s measured %6.2f  params %6.2f  %s" % (k, MAP[k], want, g, "ok" if ok else "FAIL"))
    if len(got) != len(keys): sys.exit("openscad echo failed")
    sys.exit(1 if bad else 0)
