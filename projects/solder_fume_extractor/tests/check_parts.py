#!/usr/bin/env python3
"""Geometry checks for the fume extractor STLs (run with the walkie-case conda env).

    python projects/solder_fume_extractor/tests/check_parts.py            # all checks for STLs that exist
Exit code 1 on any failure.
"""
import sys, os
import numpy as np
import trimesh

ROOT = os.path.join(os.path.dirname(__file__), '..', 'stl')
fails = []


def check(cond, msg):
    print(('  ok   ' if cond else '  FAIL ') + msg)
    if not cond: fails.append(msg)


def load(name):
    p = os.path.join(ROOT, name)
    return trimesh.load(p) if os.path.exists(p) else None


def radial_extent(mesh, z, centre):
    """Min/max distance from centre (x,y) of the section outline(s) at height z."""
    sec = mesh.section(plane_origin=[0, 0, z], plane_normal=[0, 0, 1])
    v = sec.vertices[:, :2] - np.asarray(centre)
    return np.linalg.norm(v, axis=1)


def thread_test():
    m = load('thread_test.stl')
    if m is None: return
    print('thread_test.stl')
    check(m.is_watertight, 'watertight')
    bodies = m.split(only_watertight=False)
    check(len(bodies) == 8, f'8 separate pieces (got {len(bodies)})')
    ext = m.bounds[1] - m.bounds[0]
    check(ext[0] < 180 and ext[1] < 180, f'fits the bed: {ext[0]:.0f} x {ext[1]:.0f} mm')
    check(abs(m.bounds[0][2]) < 1e-3, 'sits on z = 0')
    # stubs at (0,0) M12 and (0,30) M6, nuts at known centres
    cases = [('M12', 12, 1.75, (0, 0), [(26, 0), (50, 0), (74, 0)], 3 + 7),
             ('M6', 6, 1.0, (0, 30), [(22, 30), (40, 30), (58, 30)], 3 + 6)]
    for name, d, p, sc, nuts, zs in cases:
        rs = radial_extent(m, zs, sc); rs = rs[rs < d]          # the stub outline only
        bolt_max, bolt_min = rs.max(), rs.min()
        check(abs(bolt_max - d / 2) < 0.08, f'{name} bolt major r {bolt_max:.3f} ~ {d/2}')
        clrs = [0.25, 0.30, 0.35] if name == 'M12' else [0.20, 0.25, 0.30]   # coupon v2 radial clr (flank 0.15 on top)
        for clr, nc in zip(clrs, nuts):
            rn = radial_extent(m, 4.0, nc); rn = rn[rn < d / 2 + 1.0]   # bore outline only
            gap_crest = rn.min() - bolt_min          # nut crest vs bolt root
            gap_root = rn.max() - bolt_max           # nut root vs bolt crest
            check(abs(gap_crest - clr) < 0.08 and abs(gap_root - clr) < 0.08,
                  f'{name} nut clr {clr}: radial gaps {gap_crest:.3f} / {gap_root:.3f}')


def assembly_checks():
    """Head swing vs base top, and wire window coverage (values mirror fume_extractor.scad)."""
    h = load('head.stl')
    if h is None: return
    print('assembly')
    bh, axle_h, hdp = 36, 48, 45
    v = h.vertices - [0, 0, hdp / 2]
    v = np.c_[v[:, 0], -v[:, 2], v[:, 1]]                 # head frame -> world at tilt 0
    worst = 1e9
    for t in range(-15, 46, 5):
        a = np.radians(t); c, s_ = np.cos(a), np.sin(a)
        z = v[:, 1] * s_ + v[:, 2] * c + bh + axle_h
        worst = min(worst, z.min() - bh)
    check(worst >= 1.5, f'head clears base top over -15..45 deg by {worst:.2f} mm (>= 1.5)')
    # wire window: world-down in the head frame is at 180 - tilt deg; window 165 +- 55, wire needs +-20
    need = [180 - t for t in (-15, 45)]
    check(all(abs(n - 165) + 20 <= 55 for n in need), f'axle window 110-220 deg covers wire exits {need} with 20 deg margin')


if __name__ == '__main__':
    thread_test()
    assembly_checks()
    print('FAILED: %d' % len(fails) if fails else 'ALL OK')
    sys.exit(1 if fails else 0)
