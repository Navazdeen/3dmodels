#!/usr/bin/env python3
"""Every snap hook must reach behind the PCB: count the bezel's pieces in the thin slab
just behind the board's back face. Expect one per hook (top + bottom lists in params.scad)."""
import os, re, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__))
part = sys.argv[1] if len(sys.argv) > 1 else "bezel"
src = open(os.path.join(here, "params.scad")).read()
want = sum(len(re.search(r"%s\s*=\s*\[([^\]]*)\]" % k, src).group(1).split(",")) for k in ("hook_x_top", "hook_x_bot"))
with tempfile.TemporaryDirectory() as t:
    scad, stl = os.path.join(t, "c.scad"), os.path.join(t, "c.stl")
    open(scad, "w").write('include <%s/params.scad>\ninclude <%s/board.scad>\ninclude <%s/bezel.scad>\n'
        'intersection(){ %s(); bx(0, pcb[0], 0, pcb[1], zb()-0.5, zb()-0.05); }\n' % (here, here, here, part))
    r = subprocess.run(["openscad", "-o", stl, scad], capture_output=True, text=True)
    if r.returncode and "empty" not in r.stderr.lower() or "unknown module" in r.stderr.lower():
        sys.exit("openscad failed:\n" + r.stderr[-800:])
    tris, cur = [], []
    for line in (open(stl) if os.path.exists(stl) else []):
        p = line.split()
        if p and p[0] == "vertex":
            cur.append((round(float(p[1]), 3), round(float(p[2]), 3)))
            if len(cur) == 3: tris.append(cur); cur = []
# union-find triangles that share a vertex -> separate pieces
parent = {}
def f(a):
    while parent.setdefault(a, a) != a: a = parent[a]
    return a
for tr in tris:
    for v in tr[1:]: parent[f(v)] = f(tr[0])
pieces = len({f(tr[0]) for tr in tris})
print("%s: catches behind the board: %d (want %d)" % (part, pieces, want))
sys.exit(0 if pieces == want else 1)
