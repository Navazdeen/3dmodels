"""params.scad must carry the owner's caliper sizes from measured/measurements.json
(saved from measure.html, https://claude.ai/artifact/HF5cN4gy5Qz4jwfsd36Z3g)."""
import json, os
import pytest
from conftest import PROJ, scad_echo

KEYS = ["pen_d", "pencil_d", "chalk_d", "pin_d"]
PATH = os.path.join(PROJ, "measured", "measurements.json")


def load():
    if not os.path.exists(PATH):
        pytest.skip("no measurements saved yet")
    return json.load(open(PATH))


def test_params_match_measurements():
    m = load()
    keys = [k for k in m["measured"] if k in KEYS]
    got = scad_echo(keys)
    for k, g in zip(keys, got):
        assert abs(g - m["values"][k]) < 0.001, k


def test_measured_flag():
    m = load()
    assert scad_echo(["MEASURED"])[0] == all(k in m["measured"] for k in KEYS)
