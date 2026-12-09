"""Shared helpers for the aari pattern scale tests.

Run: ~/.venvs/3dmodels/bin/pytest projects/aari_pattern_scale/tests -v
"""
import ast, os, re, subprocess, sys, tempfile
import numpy as np
import trimesh
from shapely.geometry import Polygon, MultiPolygon

HERE = os.path.dirname(os.path.abspath(__file__))
PROJ = os.path.dirname(HERE)
STL_DIR = os.path.join(PROJ, "stl")
_cache = {}


def _defs_args(defs):
    args = []
    for k, v in (defs or {}).items():
        args += ["-D", "%s=%s" % (k, v if not isinstance(v, str) else '"%s"' % v)]
    return args


def _parse(v):
    v = v.strip().replace("true", "True").replace("false", "False").replace("undef", "None")
    return ast.literal_eval(v)


def scad_echo(exprs, include="params.scad", defs=None):
    """Evaluate OpenSCAD expressions with <include> loaded; returns python values.
    Raises RuntimeError if OpenSCAD reports an error or assertion."""
    incs = include if isinstance(include, (list, tuple)) else [include]
    with tempfile.TemporaryDirectory() as t:
        f = os.path.join(t, "e.scad")
        body = "".join("include <%s>\n" % os.path.join(PROJ, i) for i in incs)
        body += "".join('echo("V", %s);\n' % e for e in exprs)
        open(f, "w").write(body)
        out = os.path.join(t, "e.echo")
        r = subprocess.run(["openscad", "-o", out] + _defs_args(defs) + [f], capture_output=True, text=True)
        text = open(out).read() if os.path.exists(out) else ""
        if "ERROR" in r.stderr or "Assertion" in r.stderr or r.returncode != 0:
            raise RuntimeError(r.stderr)
    vals = [_parse(m) for m in re.findall(r'^ECHO: "V", (.*)$', text, re.M)]
    if len(vals) != len(exprs):
        raise RuntimeError("echo count mismatch: %r\n%s" % (vals, text))
    return vals


def export_stl(scad, part, defs=None, stacked=False):
    """Export PART=<part> of <scad> (path relative to the project) to stl/ and load it.
    stacked=True builds it layer by layer with common/tools/stack_layers.py."""
    key = (scad, part, tuple(sorted((defs or {}).items())), stacked)
    if key in _cache:
        return _cache[key]
    os.makedirs(STL_DIR, exist_ok=True)
    name = part + ("_stacked" if stacked and part.startswith("bevel") else "")
    name = "%s.stl" % name if not defs else "%s_%d.stl" % (name, abs(hash(key)) % 10**6)
    out = os.path.join(STL_DIR, name)
    if stacked:
        sys.path.insert(0, os.path.join(PROJ, "..", "..", "common", "tools"))
        import stack_layers
        d = ["%s=%s" % (k, v if not isinstance(v, str) else '"%s"' % v) for k, v in (defs or {}).items()]
        stack_layers.build(os.path.join(PROJ, scad), part, out, d)
    else:
        r = subprocess.run(["openscad", "-q", "-o", out, "-D", 'PART="%s"' % part] + _defs_args(defs)
                           + [os.path.join(PROJ, scad)], capture_output=True, text=True)
        if r.returncode != 0 or not os.path.exists(out):
            raise RuntimeError(r.stderr)
    m = trimesh.load(out, force="mesh")
    _cache[key] = m
    return m


def loops_at(mesh, z):
    """Closed section loops at height z as shapely Polygons (no nesting resolved)."""
    sec = mesh.section(plane_origin=[0, 0, z], plane_normal=[0, 0, 1])
    if sec is None:
        return []
    polys = []
    for d in sec.discrete:
        p = Polygon(np.asarray(d)[:, :2])
        if p.area > 1e-6:
            polys.append(p.buffer(0))
    return polys


def mid_section(mesh, z=None):
    """Section at height z (default mid-thickness) as a MultiPolygon with holes."""
    if z is None:
        z = (mesh.bounds[0][2] + mesh.bounds[1][2]) / 2
    loops = loops_at(mesh, z)
    depth = [sum(1 for o in loops if o is not p and o.contains(p.representative_point()) and o.area > p.area)
             for p in loops]
    shells = []
    for i, p in enumerate(loops):
        if depth[i] % 2 == 0:
            holes = [q for j, q in enumerate(loops) if depth[j] == depth[i] + 1 and p.contains(q.representative_point())]
            shells.append(Polygon(p.exterior.coords, [h.exterior.coords for h in holes]))
    return MultiPolygon(shells)


def ring_min_radius(ring, centre=None):
    """Smallest distance from a hole's centroid (or given centre) to its boundary."""
    poly = Polygon(ring)
    c = poly.centroid if centre is None else centre
    return poly.exterior.distance(c) if hasattr(c, "x") else poly.exterior.distance(Polygon([c]).centroid)
