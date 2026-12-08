"""Build the 3D viewer: python3 viewer/build_viewer.py 1.0  ->  viewer.html (beside fume_extractor.scad).
Same page as the espnow walkie viewer: assembled meshes embedded, print STLs as download links beside the page.
Export the assembled pieces first (stl/asm/asm_*.stl, PART="asm_..." with -D '$tq=0.35' for light threads)."""
import base64, json, os, sys
import trimesh

HERE = os.path.dirname(os.path.abspath(__file__))
TOP = os.path.join(HERE, "..")
STL = os.path.join(TOP, "stl")
PRINT = [("thread_test", "Thread test", "print first, ~31 min: 1/2/3 notches = tighter/middle/looser (v1.4 uses 3 on both)"),
         ("head", "Head", "back face down, as exported"), ("grill", "Magnetic grill", "grill face down"),
         ("axle", "Hinge axle, print 2", "flange down; hollow, carries the fan wire"),
         ("knob", "Hinge cap knob, print 2", "open end down"),
         ("arm_r", "Right arm", "lying flat; open fan-wire slot on the bed face"),
         ("wire_cover_test", "Wire-cover fit test", "3 covers, 1/2/3 dots = 0.05/0.10/0.15 mm; keep the firm one"),
         ("wire_cover", "Wire-slot cover", "wide face down; slides up into the right arm's slot"), ("arm_l", "Left arm", "lying flat"),
         ("base", "Base shell", "top face down, about 3 h"), ("lid", "Tray lid", "as exported; every board has its own pocket"),
         ("screw", "M6 lid screw, print 4", "head down")]
# colour, roughness, explode vector per slider step, group
SHELL, TRAY, IVORY, ACC = 0x2b2f36, 0x4a4f57, 0xece9e2, 0xd9772b
# explode: how it comes apart, per slider step (x, y, z). The base shell stays put; the tray drops out
# underneath with its boards just above it; arms then knobs slide out along the hinge; the head lifts;
# grill, pad and magnets come off along the head's face normal (head tilted TILT = 15 deg, aiming down).
import math
T = math.radians(15); FN = (0, -math.cos(T), -math.sin(T))          # head front normal in world
def head_plus(k): return [round(FN[0] * k, 3), round(FN[1] * k, 3), round(1.2 + FN[2] * k, 3)]
TRAYP = [0, 0, -1.0]
ASM = {"asm_base": [SHELL, .65, [0, 0, 0], "shell"],
       "asm_lid": [TRAY, .6, [0, 0, -1.5], "tray"], "asm_screws": [0xc8ccd2, .5, [0, 0, -2.4], "screws"],
       "asm_arm_r": [SHELL, .6, [1.0, 0, .6], "head"], "asm_wire_cover": [0x3a3f47, .6, [1.4, 0, .2], "head"], "asm_arm_l": [SHELL, .6, [-1.0, 0, .6], "head"],
       "asm_knobs": None, "asm_axles": None,
       "asm_head": [IVORY, .55, [0, 0, 1.2], "head"], "asm_grill": [ACC, .5, head_plus(1.6), "head"],
       "asm_b_fan": [0x1d1f22, .7, [0, 0, 1.2], "parts"], "asm_b_fan_hub": [0x33363b, .6, [0, 0, 1.2], "parts"],
       "asm_b_pad": [0x111214, .9, head_plus(0.9), "parts"], "asm_b_magnets": [0xd7dade, .25, head_plus(1.25), "parts"],
       "asm_b_cells": [0x3b7bd4, .45, TRAYP, "parts"], "asm_b_bms": [0x2f8f5b, .5, TRAYP, "parts"],
       "asm_b_charger": [0x4fae7b, .5, TRAYP, "parts"], "asm_b_mt3608": [0xa67fd1, .5, TRAYP, "parts"],
       "asm_b_pwm": [0xe5a93c, .5, TRAYP, "parts"], "asm_b_pwm_knob": [0x24272c, .6, [0, -0.8, -1.0], "parts"],
       "asm_wires": [0xe0662f, .7, TRAYP, "wires"]}
# left and right halves of the knobs and axles explode in opposite directions: split them by side
SPLIT = {"asm_knobs": [ACC, .5, 2.0, .6, "head"], "asm_axles": [0xbfbab0, .5, 0.5, 1.2, "head"]}

KEY = [("asm_head", "Head (printed)"), ("asm_grill", "Grill and cap knobs (printed)"), ("asm_base", "Base shell and arms (printed)"), ("asm_wire_cover", "Wire-slot cover (printed)"),
       ("asm_lid", "Tray lid (printed)"), ("asm_screws", "M6 lid screws (printed)"), ("asm_b_fan", "60 x 25 mm 12 V fan"), ("asm_b_pad", "10 mm carbon pad"),
       ("asm_b_magnets", "8 magnets 4 x 1.3 mm"), ("asm_b_cells", "2 x 18650 (2S)"), ("asm_b_bms", "HX-2S-JH10 BMS"),
       ("asm_b_charger", "Type-C 2S charger"), ("asm_b_mt3608", "MT3608 boost to 12 V"), ("asm_b_pwm", "HW-687 PWM board"),
       ("asm_b_pwm_knob", "Speed knob"), ("asm_wires", "Wires (routes are indicative)")]


def main(version):
    meshes = {}
    for k in list(ASM):
        m = trimesh.load(os.path.join(STL, "asm", k + ".stl"), force="mesh")
        if k in SPLIT:
            col, rough, ex, ez, grp = SPLIT[k]; del ASM[k]
            bodies = m.split(only_watertight=False)
            for side, nm in ((1, "_r"), (-1, "_l")):
                half = trimesh.util.concatenate([b for b in bodies if side * b.centroid[0] > 0])
                ASM[k + nm] = [col, rough, [side * ex, 0, ez], grp]
                meshes[k + nm] = base64.b64encode(half.export(file_type="stl")).decode()
            continue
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
