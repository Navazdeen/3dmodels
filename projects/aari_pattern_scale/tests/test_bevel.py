import pytest
from shapely.geometry import Point, Polygon
from conftest import scad_echo, export_stl, loops_at, mid_section

T, LAND, W = scad_echo(["t", "land", "w"])
C = Point(10, 10)


@pytest.fixture(scope="module")
def mesh():
    return export_stl("tests/bevel_sample.scad", "bevel_sample")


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
