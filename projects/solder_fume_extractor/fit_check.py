"""Fit check (ported from espnow_walkie_talkie/case/fit_check.py): every printed and bought part,
assembled, against every other; the same with bought parts grown for seller variance; the tray
dropping out of the base; each board lifting out of its pocket; and the head swinging through its tilt.

Export first:  ./export_fit.sh   (full-resolution PART="asm_*" pieces into stl/fit/)
Usage: python fit_check.py [grow_mm]     exit 1 on any undesigned collision
"""
import os, sys
import numpy as np
import trimesh

FIT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "stl", "fit")
PRINTED = {"base": "asm_base", "lid": "asm_lid", "screws": "asm_screws", "arm r": "asm_arm_r", "wire cover": "asm_wire_cover", "arm l": "asm_arm_l",
           "head": "asm_head", "grill": "asm_grill", "axles": "asm_axles", "knobs": "asm_knobs"}
BOUGHT = {"fan": "asm_b_fan", "pad": "asm_b_pad", "magnets": "asm_b_magnets", "cells": "asm_b_cells", "BMS": "asm_b_bms",
          "charger": "asm_b_charger", "MT3608": "asm_b_mt3608", "PWM board": "asm_b_pwm", "speed knob": "asm_b_pwm_knob"}
TRAY = ["lid", "cells", "BMS", "charger", "MT3608", "PWM board"]       # drops out of the base together (screws out first)
HEAD = ["head", "grill", "axles", "fan", "pad", "magnets"]                           # tilts together
# designed contacts: touching on purpose (at exact size they must still only touch)
SKIP = {
    ("cells", "lid"): "in their saddles, between the end stops",
    ("BMS", "lid"): "on its rails inside its rim",
    ("charger", "lid"): "on its posts inside its rim",
    ("MT3608", "lid"): "on its edge rails inside its rim",
    ("PWM board", "lid"): "on its standoffs",
    ("PWM board", "base"): "pot bushing through the front wall, nut in the flush recess",
    ("speed knob", "base"): "on the pot shaft, in front of the wall",
    ("speed knob", "PWM board"): "on the pot shaft",
    ("charger", "base"): "USB-C in its opening",
    ("cells", "base"): "hold-down ribs 0.3 above",
    ("BMS", "base"): "hold-down finger 0.3 above",
    ("fan", "head"): "screwed to its bosses",
    ("pad", "grill"): "in the grill's cage",
    ("pad", "fan"): "against the fan face",
    ("magnets", "head"): "glued in its pockets",
    ("magnets", "grill"): "glued in its pockets",
    ("axles", "head"): "hex flange in the side-wall pocket",
    ("axles", "arm r"): "turns in its bore", ("axles", "arm l"): "turns in its bore",
    ("knobs", "axles"): "screwed on", ("knobs", "arm r"): "clamps it", ("knobs", "arm l"): "clamps it",
    ("arm r", "base"): "tenon in its slot", ("arm l", "base"): "tenon in its slot",
    ("arm r", "head"): "rosette teeth mesh", ("arm l", "head"): "rosette teeth mesh",
    ("screws", "lid"): "heads in the countersinks", ("screws", "base"): "in the boss threads",
    ("lid", "base"): "slides in; tongues close the notches",
    ("speed knob", "lid"): "in front of the wall, on the shaft",
    ("grill", "fan"): "cage stops short of the fan face",
}


def _load(name):
    return trimesh.load(os.path.join(FIT, f"{name}.stl"), force="mesh")


def parts():
    return {**{k: _load(v) for k, v in PRINTED.items()}, **{k: _load(v) for k, v in BOUGHT.items()}}


def grown(m, g):
    """each separate body grown by g on all sides, about its own centre"""
    out = []
    for b in m.split(only_watertight=False):
        b = b.copy(); ext = b.bounds[1] - b.bounds[0]; c = (b.bounds[0] + b.bounds[1]) / 2
        b.apply_translation(-c); b.apply_scale((ext + 2 * g) / np.maximum(ext, 1e-6)); b.apply_translation(c)
        out.append(b)
    return trimesh.util.concatenate(out)


def hit(a, b, tol=0.02):
    """the overlap of two meshes, or None; tol ignores flat contact and mesh noise"""
    if np.any(a.bounds[0] > b.bounds[1]) or np.any(b.bounds[0] > a.bounds[1]):
        return None
    h = trimesh.boolean.intersection([a, b], engine="manifold")
    if h.is_empty or h.volume < tol:
        return None
    if h.volume / max(h.area / 2, 1e-9) < 0.03:     # thinner than 0.03 mm: coincident faces (contact), not a collision
        return None
    return h


def _skip(a, b):
    return (a, b) in SKIP or (b, a) in SKIP


# parts that screw onto each other: the thread phase is free, so turn a about the axis until it meshes
THREADED = {("knobs", "axles"): ([1, 0, 0], [0, 0, 84.0], 1.75)}   # axis, point, pitch (both knobs share the hinge axis)
# designed interference (mm3, why)
PRESS = {("PWM board", "speed knob"): (400, "knob pressed onto the pot shaft")}


def threaded_ok(p, a, b):
    """True when every body of the screwed-on part can be turned within one turn to touch only"""
    key = (a, b) if (a, b) in THREADED else (b, a)
    ax, pt, _ = THREADED[key]
    for body in p[key[0]].split(only_watertight=False):
        if hit(body, p[key[1]]) is None:
            continue
        if not any(hit(body.copy().apply_transform(trimesh.transformations.rotation_matrix(np.radians(d), ax, pt)), p[key[1]]) is None
                   for d in range(5, 360, 5)):
            return False
    return True


def check(p, grow=0.0):
    """(a, b, volume, where) for every undesigned collision"""
    if grow:
        p = dict(p)
        for k in BOUGHT:
            p[k] = grown(p[k], grow)
    names = list(p); out = []
    for i, a in enumerate(names):
        for b in names[i + 1:]:
            if grow and (_skip(a, b) or (a in PRINTED and b in PRINTED)):
                continue
            h = hit(p[a], p[b])
            if h is not None and ((a, b) in THREADED or (b, a) in THREADED) and threaded_ok(p, a, b):
                continue
            lim = PRESS.get((a, b)) or PRESS.get((b, a))
            if h is not None and lim and h.volume <= lim[0]:
                continue
            if h is not None:
                out.append((a, b, round(float(h.volume), 3), np.round(h.centroid, 1).tolist()))
    return out


def tray_drops_out(p):
    """lower the whole tray out of the base: nothing on it may catch on the shell, bosses, ribs or finger"""
    bad = []
    for dz in (0.3, 1, 2, 4, 8, 14, 22, 32, 40):
        for k in TRAY:
            m = p[k].copy(); m.apply_translation([0, 0, -dz])
            if hit(m, p["base"], tol=0.05) is not None:
                bad.append((k, "base", dz))
    return sorted(set((a, b) for a, b, _ in bad)), bad


def boards_lift_out(p):
    """each bought part on the tray lifts straight up out of its pocket"""
    bad = []
    for k in ["cells", "BMS", "charger", "MT3608", "PWM board"]:
        for dz in (0.3, 1, 2, 4, 8):
            m = p[k].copy(); m.apply_translation([0, 0, dz])
            for o in ["lid", "screws"] + [x for x in ["cells", "BMS", "charger", "MT3608", "PWM board"] if x != k]:
                if hit(m, p[o], tol=0.05) is not None:
                    bad.append((k, o, dz)); break
    return bad


BH, AXLE_H = 36, 48     # fume_extractor.scad: bh, axle_h
# parts that go through the shell wall on purpose, as plan boxes (x0, x1, y0, y1)
THROUGH = {"PWM board": [(-60, 60, -60, -46.0, "pot bushing through the front wall")],
           "charger": [(-60, 60, 46.9, 60, "rear PCB edge and USB-C receptacle at the rear opening")]}


def inside_footprint(p, margin=0.3):
    """every tray part stays inside the lid's outline (else it can't pass the shell wall)"""
    lid = p["lid"]; sec = lid.section(plane_origin=[0, 0, 1.0], plane_normal=[0, 0, 1])
    pl, T = sec.to_2D()
    from shapely.geometry import Point, Polygon
    poly = max(pl.polygons_full, key=lambda q: q.area)
    shrink = Polygon(poly.exterior).buffer(-margin)      # the outline only, not the screw holes
    bad = []
    for k in ["cells", "BMS", "charger", "MT3608", "PWM board", "screws"]:
        v = p[k].vertices
        keep = np.ones(len(v), bool)
        for (x0, x1, y0, y1, why) in THROUGH.get(k, []):   # designed to pass through the wall (world x-y)
            keep &= ~((v[:, 0] >= x0) & (v[:, 0] <= x1) & (v[:, 1] >= y0) & (v[:, 1] <= y1))
        v2 = trimesh.transform_points(v[keep], np.linalg.inv(T))[:, :2]
        out = [x for x in v2[::7] if not shrink.contains(Point(x))]
        if out:
            bad.append((k, len(out)))
    return bad


def head_swing(p, tilts=range(-15, 46, 5), tilt0=15):
    """rotate the head group about the axle from the exported tilt to each tilt: no collision with the base"""
    ax = [0, 0, BH + AXLE_H]; bad = []
    for t in tilts:
        R = trimesh.transformations.rotation_matrix(np.radians(t - tilt0), [1, 0, 0], ax)
        for k in HEAD:
            m = p[k].copy(); m.apply_transform(R)
            if hit(m, p["base"], tol=0.05) is not None:
                bad.append((k, "base", t))
    return bad


if __name__ == "__main__":
    g = float(sys.argv[1]) if len(sys.argv) > 1 else 0.0
    p = parts(); fails = 0
    for label, res in [("exact size", check(p))] + ([(f"bought parts grown {g} mm", check(p, g))] if g else []):
        print(f"== collisions, {label}")
        for a, b, v, c in res:
            tag = "designed contact OVERLAPS" if _skip(a, b) else "COLLISION"
            print(f"  FAIL {tag}: {a} x {b}: {v} mm3 at {c}"); fails += 1
    print("== tray drops out of the base")
    pairs, raw = tray_drops_out(p)
    for a, b in pairs:
        print(f"  FAIL {a} catches on {b} (first at {min(d for x, y, d in raw if (x, y) == (a, b))} mm)"); fails += 1
    print("== boards lift out of their pockets")
    for a, b, d in boards_lift_out(p):
        print(f"  FAIL {a} catches on {b} at +{d} mm"); fails += 1
    print("== tray parts inside the lid outline")
    for k, n in inside_footprint(p):
        print(f"  FAIL {k}: {n} sample points outside the lid outline"); fails += 1
    print("== head swing -15..45 deg")
    for a, b, t in head_swing(p):
        print(f"  FAIL {a} hits {b} at {t} deg"); fails += 1
    print("FAILED: %d" % fails if fails else "ALL OK")
    sys.exit(1 if fails else 0)
