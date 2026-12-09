import numpy as np
import pytest
from shapely.geometry import LineString, Polygon
from conftest import scad_echo, export_stl, mid_section

TIP, PIN, T, TR, TW = scad_echo(["tip_d", "pin_d", "t", "t_ring", "t_wheel"])
CLR_STEPS, PIN_STEPS = scad_echo(["clr_steps", "pin_steps"], include=["params.scad", "coupon.scad"])


@pytest.fixture(scope="module")
def coupon():
    return export_stl("coupon.scad", "coupon")


def holes(mesh):
    sec = mid_section(mesh)
    big = max(sec.geoms, key=lambda p: p.area)
    return big, [Polygon(r) for r in big.interiors]


def round_holes(hs):
    out = []
    for h in hs:
        x0, y0, x1, y1 = h.bounds
        if abs((x1 - x0) - (y1 - y0)) < 0.2:
            out.append((h.centroid.x, h.centroid.y, h.exterior.distance(h.centroid)))
    return out


def test_coupon_holes(coupon):
    _, hs = holes(coupon)
    assert len(hs) >= 5 + 5 + 3
    rh = round_holes(hs)
    radii = sorted(r for _, _, r in rh)
    for c in CLR_STEPS:
        assert any(abs(r - (TIP + c) / 2) < 0.03 for r in radii), ("pen", c)
    for c in PIN_STEPS:
        assert any(abs(r - (PIN + c) / 2) < 0.03 for r in radii), ("pin", c)
    slots = [h for h in hs if (h.bounds[2] - h.bounds[0]) > 7]
    assert len(slots) == 5
    widths = sorted(h.bounds[3] - h.bounds[1] for h in slots)
    for c, wdt in zip(sorted(CLR_STEPS), widths):
        assert abs(wdt - (TIP + c)) < 0.05


def test_coupon_labels(coupon):
    big, _ = holes(coupon)
    y = big.bounds[3] - 0.6
    cut = big.intersection(LineString([(big.bounds[0] - 1, y), (big.bounds[2] + 1, y)]))
    segs = list(getattr(cut, "geoms", [cut]))
    assert len(segs) - 1 == sum(range(1, 6))       # 1+2+3+4+5 notches over the five columns


def test_coupon_one_body_fits(coupon):
    assert coupon.is_watertight
    assert len(coupon.split(only_watertight=False)) == 1
    ext = coupon.bounds[1] - coupon.bounds[0]
    assert ext[0] <= 80 and ext[1] <= 40
    assert abs(ext[2] - T) < 0.01


def test_mesh_pair():
    ring = export_stl("coupon.scad", "mesh_ring")
    wheel = export_stl("coupon.scad", "mesh_wheel")
    assert ring.is_watertight and wheel.is_watertight
    assert abs((ring.bounds[1] - ring.bounds[0])[2] - TR) < 0.01
    assert abs((wheel.bounds[1] - wheel.bounds[0])[2] - TW) < 0.01
    r = np.hypot(ring.vertices[:, 0], ring.vertices[:, 1])
    assert abs(r.max() - 60) < 0.1 and abs(r.min() - 47) < 0.1
    ext = wheel.bounds[1] - wheel.bounds[0]
    assert abs(ext[0] - 32) < 0.2 and abs(ext[1] - 32) < 0.2   # 30T tip diameter
