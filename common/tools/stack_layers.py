#!/usr/bin/env python3
"""Build a layered OpenSCAD part fast: export each layer separately, merge with manifold3d.

OpenSCAD 2021's CGAL union of stacked bevel layers takes 10+ minutes for a busy
template. Each single layer exports in a second or two, and manifold3d unions
them almost instantly.

The model must echo("LAYERS", n) and honour -D LAYER=i (emit only layer i),
as bevel_plate() in common/openscad/double_bevel.scad does.

Usage: stack_layers.py model.scad PART out.stl [-D key=value ...] [-j JOBS]
"""
import argparse, os, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
import numpy as np
import trimesh
import manifold3d as mf


def layer_count(scad, defs):
    with tempfile.TemporaryDirectory() as t:
        out = os.path.join(t, "e.echo")
        subprocess.run(["openscad", "-o", out, "-D", 'PART="none"'] + defs + [scad], capture_output=True, text=True)
        m = re.search(r'ECHO: "LAYERS", (\d+)', open(out).read() if os.path.exists(out) else "")
    if not m:
        sys.exit("model does not echo LAYERS")
    return int(m.group(1))


def export_layer(scad, part, defs, i, tmp):
    out = os.path.join(tmp, "l%02d.stl" % i)
    r = subprocess.run(["openscad", "-q", "-o", out, "-D", 'PART="%s"' % part, "-D", "LAYER=%d" % i] + defs + [scad],
                       capture_output=True, text=True)
    if r.returncode or not os.path.exists(out):
        raise RuntimeError("layer %d: %s" % (i, r.stderr))
    return out


def to_manifold(path):
    m = trimesh.load(path, force="mesh")
    m.merge_vertices()
    return mf.Manifold(mf.Mesh(vert_properties=np.asarray(m.vertices, np.float32),
                               tri_verts=np.asarray(m.faces, np.uint32)))


def build(scad, part, out, defs=(), jobs=os.cpu_count()):
    defs = sum([["-D", d] for d in defs], [])
    n = layer_count(scad, defs)
    with tempfile.TemporaryDirectory() as tmp:
        with ThreadPoolExecutor(jobs) as ex:
            paths = list(ex.map(lambda i: export_layer(scad, part, defs, i, tmp), range(n)))
        solid = mf.Manifold.batch_boolean([to_manifold(p) for p in paths], mf.OpType.Add)
    mesh = solid.to_mesh()
    trimesh.Trimesh(np.asarray(mesh.vert_properties)[:, :3], np.asarray(mesh.tri_verts)).export(out)
    return out


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("scad"); ap.add_argument("part"); ap.add_argument("out")
    ap.add_argument("-D", action="append", default=[])
    ap.add_argument("-j", type=int, default=os.cpu_count())
    a = ap.parse_args()
    build(a.scad, a.part, a.out, a.D, a.j)
