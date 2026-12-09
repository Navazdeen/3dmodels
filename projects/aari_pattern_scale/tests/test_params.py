import pytest
from conftest import scad_echo


def test_derived_width():
    assert scad_echo(["w", "tip_d"]) == pytest.approx([1.0, 0.7])


def test_lobes():
    assert scad_echo(["[for (z = wheel_z) ring_z / gcd_(ring_z, z)]"]) == [[16, 8, 12, 32, 24]]


def test_web_assert_fires():
    with pytest.raises(RuntimeError):
        scad_echo(["w"], defs={"pen_d": 4.0})
