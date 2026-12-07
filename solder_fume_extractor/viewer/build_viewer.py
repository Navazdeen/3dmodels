"""Build the 3D viewer: python3 viewer/build_viewer.py 1.0  ->  viewer.html (beside fume_extractor.scad).
Same page as the espnow walkie viewer: assembled meshes embedded, print STLs as download links beside the page.
Export the assembled pieces first (stl/asm/asm_*.stl, PART="asm_..." with -D '$tq=0.35' for light threads)."""
import base64, json, os, sys
import trimesh

HERE = os.path.dirname(os.path.abspath(__file__))
TOP = os.path.join(HERE, "..")
STL = os.path.join(TOP, "stl")
PRINT = [("thread_test", "Thread test", "print first, ~34 min: 1/2/3 notches = 0.15/0.25/0.35 mm thread clearance"),
         ("head", "Head", "back face down, as exported"), ("grill", "Magnetic grill", "grill face down"),
         ("axle", "Hinge axle, print 2", "flange down; hollow, carries the fan wire"),
         ("knob", "Hinge cap knob, print 2", "open end down"),
         ("arm_r", "Right arm", "lying flat; has the fan-wire channel"), ("arm_l", "Left arm", "lying flat"),
         ("base", "Base shell", "top face down, about 3 h"), ("lid", "Tray lid", "as exported; every board has its own pocket"),
         ("screw", "M6 lid screw, print 4", "head down")]
# colour, roughness, explode vector per slider step, group
SHELL, TRAY, IVORY, ACC = 0x2b2f36, 0x4a4f57, 0xece9e2, 0xd9772b
ASM = {"asm_base": [SHELL, .65, [0, 0, 1.6], "shell"], "asm_lid": [TRAY, .6, [0, 0, -.6], "tray"], "asm_screws": [0xc8ccd2, .5, [0, 0, -1.2], "tray"],
       "asm_arm_r": [SHELL, .6, [.6, 0, 2.2], "head"], "asm_arm_l": [SHELL, .6, [-.6, 0, 2.2], "head"],
       "asm_head": [IVORY, .55, [0, 0, 3.2], "head"], "asm_grill": [ACC, .5, [0, -1.6, 3.6], "head"],
       "asm_axles": [0xbfbab0, .5, [0, 0, 3.2], "head"], "asm_knobs": [ACC, .5, [0, 0, 2.2], "head"],
       "asm_b_fan": [0x1d1f22, .7, [0, 0, 3.2], "parts"], "asm_b_fan_hub": [0x33363b, .6, [0, 0, 3.2], "parts"],
       "asm_b_pad": [0x111214, .9, [0, -.8, 3.4], "parts"], "asm_b_magnets": [0xd7dade, .25, [0, -.4, 3.4], "parts"],
       "asm_b_cells": [0x3b7bd4, .45, [0, 0, .4], "parts"], "asm_b_bms": [0x2f8f5b, .5, [0, 0, .5], "parts"],
       "asm_b_charger": [0x4fae7b, .5, [0, 0, .5], "parts"], "asm_b_mt3608": [0xa67fd1, .5, [0, 0, .5], "parts"],
       "asm_b_pwm": [0xe5a93c, .5, [0, 0, .5], "parts"], "asm_b_pwm_knob": [0x24272c, .6, [0, -.8, .5], "parts"],
       "asm_wires": [0xe0662f, .7, [0, 0, .5], "wires"]}
KEY = [("asm_head", "Head (printed)"), ("asm_grill", "Grill and cap knobs (printed)"), ("asm_base", "Base shell and arms (printed)"),
       ("asm_lid", "Tray lid (printed)"), ("asm_b_fan", "60 x 25 mm 12 V fan"), ("asm_b_pad", "10 mm carbon pad"),
       ("asm_b_magnets", "8 magnets 4 x 2 mm"), ("asm_b_cells", "2 x 18650 (2S)"), ("asm_b_bms", "HX-2S-JH10 BMS"),
       ("asm_b_charger", "Type-C 2S charger"), ("asm_b_mt3608", "MT3608 boost to 12 V"), ("asm_b_pwm", "HW-687 PWM board"),
       ("asm_b_pwm_knob", "Speed knob"), ("asm_wires", "Wires (routes are indicative)")]


def main(version):
    meshes = {}
    for k in ASM:
        m = trimesh.load(os.path.join(STL, "asm", k + ".stl"), force="mesh")
        meshes[k] = base64.b64encode(m.export(file_type="stl")).decode()
    rows = "".join(f'<li><a href="{f}.stl" download>{n}</a><span>{os.path.getsize(os.path.join(STL, f + ".stl")) / 1e6:.1f} MB, {o}</span></li>' for f, n, o in PRINT)
    page = open(os.path.join(HERE, "viewer_template.html"), encoding="utf-8").read()
    key = "".join(f'<li><i style="background:#{ASM[k][0]:06x}"></i>{n}</li>' for k, n in KEY)
    page = page.replace("%%KEY%%", key).replace("%%VERSION%%", version).replace("%%FILES%%", rows).replace("%%MESHES%%", json.dumps(meshes)).replace("%%LOOK%%", json.dumps(ASM))
    out = os.path.join(TOP, "viewer.html")
    open(out, "w", encoding="utf-8").write(page)
    print("built", out, len(page))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "dev")
