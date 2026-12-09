import numpy as np
import pytest
from shapely.geometry import Polygon
from conftest import scad_echo

INC = ["params.scad", "curves.scad"]
CHALK_D, CLR = scad_echo(["edge_d", "edge_clr"])   # widest edge tool (pencil or chalk)


def pts(expr):
    return np.array(scad_echo([expr], include=INC)[0], float)


def menger(p):
    a, b, c = p[:-2], p[1:-1], p[2:]
    ab, bc, ca = (np.linalg.norm(b - a, axis=1), np.linalg.norm(c - b, axis=1), np.linalg.norm(a - c, axis=1))
    cross = np.abs((b - a)[:, 0] * (c - a)[:, 1] - (b - a)[:, 1] * (c - a)[:, 0])
    return 2 * cross / (ab * bc * ca)


def test_grad_monotonic():
    k = menger(pts("grad_curve()")[::5])   # wider triples: echo prints ~6 significant digits
    assert np.all(np.diff(k) > -1e-4)
    s_last = 195 * 225 / 200                      # centre of the last triple (point 195 of 200)
    want = 0.0005 * (0.04 / 0.0005) ** (s_last / 225)
    assert abs(k[-1] - want) / want < 0.10


def test_grad_marks():
    m = np.array(scad_echo(["grad_marks(len=190, step=15)"], include=INC)[0], float)
    assert len(m) == 12
    assert list(m[:, 3]) == list(range(1, 13))
    from shapely.geometry import LineString, Point
    line = LineString(pts("grad_curve(len=190)"))
    s = np.array([line.project(Point(x, y)) for x, y in m[:, :2]])   # arc length along the curve
    assert np.all(np.abs(np.diff(s) - 15) < 0.1)
    assert abs(s[0] - 15) < 0.1


@pytest.mark.parametrize("expr,L", [("mango()", 25), ("leaf()", 16), ("petal()", 20)])
def test_motif_sizes(expr, L):
    p = pts(expr)
    span = np.max(np.linalg.norm(p[:, None, :] - p[None, :, :], axis=2))
    assert abs(span - L) < 0.5


@pytest.mark.parametrize("expr", ["mango()", "leaf()", "petal()"])
def test_chalk_fit(expr):
    poly = Polygon(pts(expr)).buffer(0)
    eroded = poly.buffer(-(CHALK_D + CLR) / 2)
    assert not eroded.is_empty
    assert eroded.geom_type == "Polygon"


def test_wave():
    p = pts("wave()")
    assert abs(np.ptp(p[:, 1]) - 64) < 0.1
    assert abs(np.ptp(p[:, 0]) - 4) < 0.1
    x = p[:, 0] - p[:, 0].mean()
    assert int(np.sum((x[:-1] < 0) & (x[1:] >= 0))) == 8
