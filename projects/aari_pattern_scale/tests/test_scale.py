import math
import numpy as np
import pytest
from shapely.geometry import LineString, Point, Polygon
from conftest import scad_echo, export_stl, mid_section

INC = ["params.scad", "curves.scad", "layout.scad"]
(T, W, PIN_D, PIN_CLR, EDGE_D, CLR, MIN_WEB, H, CO, GSQ, GTRI, ARCS, MANGO, LEAF, DIV,
 BORDER_Y, MARK_R, GRAD) = scad_echo(
    ["t", "w", "pin_d", "pin_clr", "edge_d", "clr", "min_web", "top_y", "compass_o", "grid_sq_o", "grid_tri_o",
     "arcs_o", "mango_o", "leaf_o", "divider_o", "border_y", "mark_r", "grad_marks_placed"], include=INC)


@pytest.fixture(scope="module")
def mesh():
    return export_stl("scale.scad", "scale", stacked=True)


@pytest.fixture(scope="module")
def mid(mesh):
    sec = mid_section(mesh)
    assert len(sec.geoms) == 1
    return sec.geoms[0]


def holes(poly):
    return [Polygon(r) for r in poly.interiors]


def near(hs, pt, d):
    return [h for h in hs if h.centroid.distance(Point(pt)) < d]


def round_hole(h, tol=0.25):
    x0, y0, x1, y1 = h.bounds
    return abs((x1 - x0) - (y1 - y0)) < tol and (x1 - x0) < 2.5


def face(mesh, z):
    return mid_section(mesh, z).geoms[0]


def test_size(mesh):
    ext = mesh.bounds[1] - mesh.bounds[0]
    assert abs(ext[0] - 200) < 0.5 and ext[1] <= 86 and abs(ext[2] - T) < 0.01
    assert mesh.is_watertight and len(mesh.split(only_watertight=False)) == 1


def test_compass(mid):
    hs = [h for h in holes(mid) if round_hole(h) and abs(h.centroid.y - CO[1]) < 0.3 and CO[0] - 0.3 <= h.centroid.x <= CO[0] + 80.3]   # the square grid's top row shares this line
    hs.sort(key=lambda h: h.centroid.x)
    pivot, pens = hs[0], hs[1:]
    assert abs(pivot.centroid.x - CO[0]) < 0.05
    assert abs(pivot.exterior.distance(pivot.centroid) - (PIN_D + PIN_CLR) / 2) < 0.03
    assert len(pens) == 16
    xs = np.array([h.centroid.x for h in pens])
    assert abs(xs[0] - CO[0] - 5) < 0.02 and np.all(np.abs(np.diff(xs) - 5) < 0.02)


def grid_holes(mid, o, size):
    return [h for h in holes(mid) if round_hole(h) and o[0] - 1 <= h.centroid.x <= o[0] + size[0] + 1
            and o[1] - 1 <= h.centroid.y <= o[1] + size[1] + 1]


def nn(hs):
    c = np.array([[h.centroid.x, h.centroid.y] for h in hs])
    d = np.linalg.norm(c[:, None] - c[None], axis=2) + np.eye(len(c)) * 99
    return d.min(axis=1)


def test_grids(mid):
    sq = grid_holes(mid, GSQ, (20, 10))
    tri = grid_holes(mid, GTRI, (20, 8.7))
    assert len(sq) >= 15 and len(tri) >= 14
    assert np.all(np.abs(nn(sq) - 5) < 0.02) and np.all(np.abs(nn(tri) - 5) < 0.02)


def test_arcs_open(mid):
    hs = [h for h in near(holes(mid), ARCS, 16) if not round_hole(h)]
    spans = sorted(h.bounds[2] - h.bounds[0] - W for h in hs)
    assert len(spans) == 3
    for s, r in zip(spans, [6, 10, 14]):
        assert abs(s - 2 * r) < 0.1


def mark_angles(poly):
    out = []
    for h in holes(poly):
        c = h.centroid
        r = math.hypot(c.x - DIV[0], c.y - DIV[1])
        if MARK_R[0] - 0.5 <= r <= MARK_R[1] + 0.5 and h.area < 5:
            out.append(math.degrees(math.atan2(c.y - DIV[1], c.x - DIV[0])) % 360)
    return sorted(out)


def test_divider(mesh):
    want = sorted(set([round(k * 22.5, 3) % 360 for k in range(16)] + [k * 30.0 for k in range(12)]))
    for z in (0.2, T - 0.2):
        got = mark_angles(face(mesh, z))
        assert len(got) == 24 == len(want)
        assert all(abs(a - b) < 0.2 for a, b in zip(got, want))


def test_webs(mid):
    hs = holes(mid)
    ext = mid.exterior
    for i, a in enumerate(hs):
        assert a.exterior.distance(ext) >= MIN_WEB - 1e-6, a.centroid
        for b in hs[i + 1:]:
            assert a.distance(b) >= MIN_WEB - 1e-6, (a.centroid, b.centroid)


def test_holes_circumscribed(mid):
    pens = [h for h in holes(mid) if round_hole(h) and abs((h.bounds[2] - h.bounds[0]) - W) < 0.15]
    assert len(pens) >= 16 + 15 + 14
    for h in pens:
        assert h.exterior.distance(h.centroid) >= W / 2 - 0.01


def test_both_faces_marked(mesh):
    for z in (0.2, T - 0.2):
        f = face(mesh, z)
        y = H - 2
        cut = f.intersection(LineString([(-5, y), (205, y)]))
        assert len(list(getattr(cut, "geoms", [cut]))) - 1 == 19, z


def test_chalk_edges(mid):
    for o in (MANGO, LEAF):
        win = [h for h in holes(mid) if h.contains(Point(o))]
        assert len(win) == 1, o
        assert not win[0].buffer(-(EDGE_D + CLR) / 2).is_empty


def test_border_slots(mid):
    slots = [h for h in holes(mid) if h.bounds[2] - h.bounds[0] > 60]
    assert len(slots) == 2
    for s, y in zip(sorted(slots, key=lambda h: -h.centroid.y), BORDER_Y):
        assert abs(s.centroid.y - y) < 0.05
        assert abs((s.bounds[3] - s.bounds[1]) - W) < 0.03


def test_dimple(mesh):
    top = face(mesh, T - 0.2)
    assert any(h.contains(Point(CO)) and h.exterior.distance(Point(CO)) > 2.5 for h in holes(top))
    low = face(mesh, T - 1.2)
    piv = [h for h in holes(low) if h.contains(Point(CO))]
    assert len(piv) == 1 and piv[0].exterior.distance(Point(CO)) < 0.6


def test_petal_window(mid):
    p = [h for h in holes(mid) if h.contains(Point(DIV[0], DIV[1] + 10))]
    assert len(p) == 1
    assert abs((p[0].bounds[3] - p[0].bounds[1]) - 20) < 0.5


def test_grad_marks(mesh):
    f = face(mesh, 0.2)
    assert len(GRAD) == 14
    for x, y, h, _ in GRAD:
        nx, ny = -math.sin(math.radians(h)), math.cos(math.radians(h))      # inward normal
        tx, ty = math.cos(math.radians(h)), math.sin(math.radians(h))
        assert not f.contains(Point(x + 1.5 * nx, y + 1.5 * ny)), (x, y)          # in the groove
        assert f.contains(Point(x + 1.5 * nx + 1.2 * tx, y + 1.5 * ny + 1.2 * ty))  # beside it


def test_wave_edge(mid, mesh):
    wave = np.array(scad_echo(["wave_placed"], include=INC)[0])
    for x, y in wave[5:-5:4]:
        cut = mid.intersection(LineString([(-10, y), (30, y)]))
        assert abs(cut.bounds[0] - x) < 0.1, y
    f = face(mesh, 0.2)
    crest = [p for p in wave if p[0] == wave[:, 0].min()]
    for x, y in crest[1:-1]:
        assert not f.contains(Point(x + 1.5, y))
