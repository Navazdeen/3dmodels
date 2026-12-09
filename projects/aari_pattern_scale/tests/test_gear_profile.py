import math
import numpy as np
import pytest
from shapely.geometry import Point, Polygon
from shapely import affinity
from conftest import scad_echo

INC = ["params.scad", "../../common/openscad/involute_gear.scad"]


def pts(expr):
    return np.array(scad_echo([expr], include=INC)[0], float)


def runs(mask):
    """Number of circular runs of True in a boolean array."""
    m = np.asarray(mask)
    return int(np.sum(m & ~np.roll(m, 1)))


@pytest.fixture(scope="module")
def g30():
    return pts("gear_points(30, 1)")


@pytest.fixture(scope="module")
def r96():
    return pts("ring_points(96, 1)")


def test_tooth_count_external(g30):
    r = np.hypot(g30[:, 0], g30[:, 1])
    assert runs(r > 15 + 0.5) == 30


def test_tips_and_roots(g30):
    r = np.hypot(g30[:, 0], g30[:, 1])
    assert abs(r.max() - 16) < 0.05
    assert abs(r.min() - 13.75) < 0.05


def test_tooth_count_ring(r96):
    r = np.hypot(r96[:, 0], r96[:, 1])
    assert runs(r < 48 - 0.5) == 96
    assert abs(r.min() - 47) < 0.05


def test_mesh_distance(g30, r96):
    ring = Point(0, 0).buffer(60, 256).difference(Polygon(r96))
    # ring_points puts tooth SPACES on k*360/z, so a wheel tooth faces +x
    wheel0 = Polygon(g30)
    a = 48 - 15
    for alpha in range(0, 13):
        spin = -alpha * (48 - 15) / 15
        w = affinity.rotate(wheel0, spin, origin=(0, 0))
        w = affinity.translate(w, a * math.cos(math.radians(alpha)), a * math.sin(math.radians(alpha)))
        assert w.intersection(ring).area < 0.01, alpha
        assert w.distance(ring) < 0.4, alpha
