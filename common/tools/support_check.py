#!/usr/bin/env python3
"""Support check: slice an STL (print orientation, bed at min Z) into layers like a slicer and report
material that has nothing under it.

Per layer k (sliced at mid-height), the part of layer k that lies further than `reach` from layer k-1
is unsupported. reach = layer_h (a 45 deg overhang) plus 0.1 for the extrusion overlap a slicer uses.
Each unsupported piece is classified:
  FLOAT   no contact at all with layer k-1 (an island in mid-air: the slicer's "floating region")
  BRIDGE  held on opposite sides or all round (> 60 % of its outline supported), span = its narrow width (< 20 mm ok)
  LEDGE   held on one side only: a flat overhang; WARN above 1.0 mm wide, FAIL above 1.5 mm (owner, 2026-12-18)
Usage: python3 support_check.py part.stl [...] [--layer 0.2]
"""
import sys, argparse
import numpy as np
import trimesh
from shapely.geometry import Polygon, MultiPolygon
from shapely.ops import unary_union

BRIDGE_MAX, LEDGE_WARN, LEDGE_FAIL, MIN_AREA = 20.0, 1.0, 1.5, 0.5     # one-sided ledges: max 1.5 (owner, 2026-12-18)


def layer_polys(m, z):
    z += 0.0137                 # off the round heights: a cut exactly through mesh vertices can drop a hole
    s = m.section(plane_origin=[0, 0, z], plane_normal=[0, 0, 1])
    if s is None:
        return Polygon()
    p2, T = s.to_2D(to_2D=np.eye(4))
    return unary_union([p.buffer(0) for p in p2.polygons_full])


def width(g):
    """narrow width of a piece: 2 x the largest inscribed radius, by erosion"""
    lo, hi = 0.0, 50.0
    for _ in range(18):
        mid = (lo + hi) / 2
        lo, hi = (mid, hi) if not g.buffer(-mid).is_empty else (lo, mid)
    return 2 * lo


def opposite_span(g, held):
    """if the held parts of g's outline are at both ends of its long axis (a strip bridging a window or slot), return the
    span between them; else None. Each end must be held across most of the strip's width, so a ledge hanging off one
    side with support touching its two corners is not mistaken for a bridge"""
    r = g.minimum_rotated_rectangle
    if r.geom_type != "Polygon":
        return None
    p = np.array(r.exterior.coords)[:4]
    e = [p[1] - p[0], p[2] - p[1]]
    a = e[0] if np.linalg.norm(e[0]) >= np.linalg.norm(e[1]) else e[1]
    L, W = np.linalg.norm(a), min(np.linalg.norm(e[0]), np.linalg.norm(e[1]))
    if W < 1e-6 or L < 1.5 * W:
        return None
    u = a / L
    t0 = min(np.dot(q, u) for q in p)
    near = [0.0, 0.0]                              # held length within W of each end
    for s in (held.geoms if hasattr(held, "geoms") else [held]):
        for c in [np.array(s.coords)]:
            for i in range(len(c) - 1):
                m = (c[i] + c[i + 1]) / 2;  ln = np.linalg.norm(c[i + 1] - c[i]);  t = np.dot(m, u) - t0
                if t < W: near[0] += ln
                elif t > L - W: near[1] += ln
    return L if min(near) > 0.7 * W else None


def check(path, lh=0.2):
    m = trimesh.load(path, force="mesh"); m.apply_translation([0, 0, -m.bounds[0][2]])
    reach = lh + 0.1
    prev = layer_polys(m, lh / 2)
    found = []
    for k in range(1, int(m.bounds[1][2] / lh)):
        z = (k + 0.5) * lh
        cur = layer_polys(m, z)
        if cur.is_empty:
            prev = cur; continue
        sup = prev.buffer(reach) if not prev.is_empty else Polygon()
        free = cur.difference(sup)
        pieces = list(free.geoms) if isinstance(free, MultiPolygon) else [free]
        for g in pieces:
            if g.is_empty or g.area < MIN_AREA:
                continue
            w = width(g)
            if w < 2 * 0.15:                       # a sliver along an edge, not a real overhang
                continue
            # which piece of this layer does it belong to, and does that piece touch layer k-1 at all?
            owner = [c for c in (cur.geoms if isinstance(cur, MultiPolygon) else [cur]) if c.intersects(g)]
            touches = any(c.intersects(prev) for c in owner) if not prev.is_empty else False
            # how much of the piece's outline rests on supported material: a ledge hangs off one side (< ~40 %);
            # a bridge or a pocket ceiling is held on opposite sides or all round
            edge = g.exterior
            frac = edge.intersection(sup.buffer(0.05)).length / edge.length if edge.length else 0
            held = edge.intersection(sup.buffer(0.05))
            sides = len(held.geoms) if hasattr(held, "geoms") else (0 if held.is_empty else 1)
            span = opposite_span(g, held) if sides >= 2 else None
            if not touches:
                kind, lvl = "FLOAT", "FAIL"
            elif frac > 0.6 or (sides >= 2 and frac > 0.3):
                kind, lvl = "BRIDGE", ("FAIL" if w > BRIDGE_MAX else "ok")
            elif span is not None:                 # a strip held at its two ends (a window's or slot's top edge)
                kind, lvl = "BRIDGE", ("FAIL" if span > BRIDGE_MAX else "ok")
            else:
                kind, lvl = "LEDGE", ("FAIL" if w > LEDGE_FAIL else "WARN" if w > LEDGE_WARN else "ok")
            if lvl != "ok":
                c = g.centroid
                found.append((lvl, kind, round(z, 2), round(g.area, 1), round(w, 2), (round(c.x, 1), round(c.y, 1))))
        prev = cur
    return found


if __name__ == "__main__":
    ap = argparse.ArgumentParser(); ap.add_argument("stl", nargs="+"); ap.add_argument("--layer", type=float, default=0.2)
    a = ap.parse_args(); bad = 0
    for p in a.stl:
        f = check(p, a.layer)
        fails = [x for x in f if x[0] == "FAIL"]; bad += len(fails)
        print(f"== {p.split('/')[-1][:-4]}  [{'FAIL' if fails else 'WARN' if f else 'PASS'}]  {len(fails)} fail, {len(f) - len(fails)} warn")
        for lvl, kind, z, ar, w, c in f[:12]:
            print(f"    {lvl} {kind:6s} z {z:5.2f}  {ar:6.1f} mm2  width {w:4.2f} mm  at {c}")
        if len(f) > 12:
            print(f"    ... {len(f) - 12} more")
    sys.exit(1 if bad else 0)
