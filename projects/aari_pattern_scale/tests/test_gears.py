import math
import numpy as np
import pytest
from shapely.geometry import Point, Polygon
from shapely import affinity
from conftest import scad_echo, export_stl, mid_section

GINC = ["params.scad", "../../common/openscad/involute_gear.scad"]
W, MIN_WEB, T_RING, T_WHEEL, Z_RING, WHEELS = scad_echo(["w", "min_web", "t_ring", "t_wheel", "ring_z", "wheel_z"])


def runs(mask):
    m = np.asarray(mask)
    return int(np.sum(m & ~np.roll(m, 1)))


def boundary_radii(ring):
    c = np.asarray(ring.coords)
    return np.hypot(c[:, 0], c[:, 1])


@pytest.fixture(scope="module")
def ring():
    return export_stl("gears.scad", "ring")


def test_ring(ring):
    ext = ring.bounds[1] - ring.bounds[0]
    assert abs(ext[0] - 120) < 0.5 and abs(ext[1] - 120) < 0.5 and abs(ext[2] - T_RING) < 0.01
    assert ext[0] <= 210 and ring.is_watertight and len(ring.split(only_watertight=False)) == 1
    inner = mid_section(ring).geoms[0].interiors[0]
    r = boundary_radii(inner)
    assert runs(r < 48 - 0.5) == Z_RING


@pytest.mark.parametrize("z", WHEELS)
def test_wheels(z):
    m = export_stl("gears.scad", "wheel%d" % z, stacked=True)
    assert m.is_watertight and len(m.split(only_watertight=False)) == 1
    assert abs((m.bounds[1] - m.bounds[0])[2] - T_WHEEL) < 0.01
    mid = mid_section(m).geoms[0]
    assert runs(boundary_radii(mid.exterior) > z / 2 + 0.5) == z
    top = mid_section(m, T_WHEEL - 0.2).geoms[0]
    assert abs(top.area - mid.area) > 1.0          # engraved tooth count on the top face


@pytest.mark.parametrize("z", WHEELS)
def test_spiral_clearance(z):
    holes = np.array(scad_echo(["spiral_holes(%d)" % z], include=GINC + ["gears.scad"])[0], float)
    r = np.hypot(holes[:, 0], holes[:, 1])
    root = z / 2 - 1.25
    assert np.all(r <= root - 2.5 - W / 2 + 1e-6) and r.min() >= 3 - 1e-6
    d = np.linalg.norm(holes[:, None] - holes[None], axis=2) + np.eye(len(holes)) * 99
    assert d.min() >= W + MIN_WEB
    assert len(holes) >= 3


@pytest.mark.parametrize("z", WHEELS)
def test_wheel_fits_ring(z):
    g, rp = scad_echo(["gear_points(%d, 1)" % z, "ring_points(96, 1)"], include=GINC)
    ring = Point(0, 0).buffer(60, 256).difference(Polygon(rp))
    wheel0 = Polygon(g)
    a = 48 - z / 2
    for alpha in np.arange(0, 15.1, 1.0):
        w = affinity.rotate(wheel0, -alpha * a / (z / 2), origin=(0, 0))
        w = affinity.translate(w, a * math.cos(math.radians(alpha)), a * math.sin(math.radians(alpha)))
        assert w.intersection(ring).area < 0.01, (z, alpha)


@pytest.mark.parametrize("z", WHEELS)
def test_wheel_label_clearance(z):
    # I3: the engraved tooth count keeps >= 0.8 mm from the pen holes' top-face openings
    m = export_stl("gears.scad", "wheel%d" % z, stacked=True)
    top = mid_section(m, T_WHEEL - 0.2).geoms[0]
    mid = mid_section(m).geoms[0]
    hs = [Polygon(r) for r in top.interiors]
    pens = [h for h in hs if any(h.intersects(Polygon(r)) for r in mid.interiors)]
    glyphs = [h for h in hs if h not in pens]
    assert glyphs
    for g in glyphs:
        assert g.exterior.distance(top.exterior) >= 0.8
        for p in pens:
            assert g.distance(p) >= 0.8, (z, g.centroid, p.centroid)
