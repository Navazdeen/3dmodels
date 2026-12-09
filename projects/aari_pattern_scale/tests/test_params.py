import pytest
from conftest import scad_echo


def test_derived_width():
    # owner decision 2026-12-09: holes and slots are sized for the fine pen
    w, tip, pen, clr = scad_echo(["w", "tip_d", "pen_d", "clr"])
    assert tip == pytest.approx(pen) and w == pytest.approx(pen + clr)


def test_edge_tool():
    # pencil and chalk run along edges and windows: those must fit the wider of the two
    edge, pencil, chalk = scad_echo(["edge_d", "pencil_d", "chalk_d"])
    assert edge == pytest.approx(max(pencil, chalk))


def test_lobes():
    assert scad_echo(["[for (z = wheel_z) ring_z / gcd_(ring_z, z)]"]) == [[16, 8, 12, 32, 24]]


def test_web_assert_fires():
    with pytest.raises(RuntimeError):
        scad_echo(["w"], defs={"pen_d": 4.0, "pencil_d": 4.0})


def test_edge_clearance():
    # owner 2026-12-09: windows and edges get 0.5 mm more clearance than the pen holes
    edge_clr, clr = scad_echo(["edge_clr", "clr"])
    assert edge_clr == pytest.approx(clr + 0.5)
