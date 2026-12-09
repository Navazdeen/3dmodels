import pytest
from shapely.geometry import Point, Polygon
from conftest import scad_echo, export_stl, loops_at, mid_section

T, LAND, W = scad_echo(["t", "land", "w"])
C = Point(10, 10)


@pytest.fixture(scope="module", params=["bevel_sample", "bevel_plate_sample", "stacked"])
def mesh(request):
    if request.param == "stacked":   # same plate, layers exported separately and merged in Python
        return export_stl("tests/bevel_plate_sample.scad", "bevel_plate_sample", stacked=True)
    return export_stl("tests/%s.scad" % request.param, request.param)


def hole_r(mesh, z):
    """Min distance from the hole centre to the hole boundary at height z."""
    holes = [p for p in loops_at(mesh, z) if p.contains(C) and p.area < 50]
    assert len(holes) == 1
    return holes[0].exterior.distance(C)


def outer_size(mesh, z):
    big = max(loops_at(mesh, z), key=lambda p: p.area)
    x0, y0, x1, y1 = big.bounds
    return x1 - x0, y1 - y0


def test_land_width(mesh):
    assert hole_r(mesh, T / 2) >= W / 2 - 0.01


def test_face_opening(mesh):
    want = W / 2 + (T / 2 - LAND / 2 - 0.1) - 0.1
    lo, hi = hole_r(mesh, 0.1), hole_r(mesh, T - 0.1)
    assert lo >= want and hi >= want
    assert abs(lo - hi) < 0.05


def test_outer_bevel(mesh):
    mx, my = outer_size(mesh, T / 2)
    fx, fy = outer_size(mesh, 0.1)
    assert mx - fx >= 2 * 0.75 and my - fy >= 2 * 0.75


def test_one_body(mesh):
    assert mesh.is_watertight
    assert len(mesh.split(only_watertight=False)) == 1


@pytest.mark.parametrize("stacked", [False, True])
def test_plate_face_cuts(stacked):
    m = export_stl("tests/bevel_plate_sample.scad", "bevel_plate_sample", stacked=stacked)
    from shapely.geometry import Point
    for z, groove, label, dimple in [(0.1, True, False, False), (T / 2, False, False, False),
                                     (T - 0.1, True, True, True), (T - 0.6, False, False, True)]:
        sec = mid_section(m, z).geoms[0]
        assert sec.contains(Point(2.3, 4)) != groove, ("groove", z)
        assert sec.contains(Point(16, 16)) != label, ("label", z)
        assert sec.contains(Point(15, 4)) != dimple, ("dimple", z)
