#!/usr/bin/env python3
"""Headless renderer for OpenSCAD models (no OpenGL needed: works on WSL).

The model routes colours through a `paint(c)` module and takes a GROUP variable:
    GROUP = "all";
    module paint(c){ if (GROUP=="all") color(c) children(); else if (str(c)==GROUP) children(); }
For each colour, the script exports one STL, then rasterises everything with a numpy
z-buffer (orthographic projection, two-sided Lambert shading, 2x supersampling).

Usage:
  render_views.py model.scad out.png --colors "[0.2, 0.2, 0.2]|[1, 0.5, 0]" \
      [-D 'PART="x"' ...] [--views "25,-60;15,120"] [--title "..."] [--size 900]
  render_views.py --stl a.stl:#ff6600 b.stl:#333333 out.png ...   (pre-exported STLs)
"""
import sys, os, re, argparse, subprocess, tempfile
import numpy as np
from PIL import Image, ImageDraw, ImageFont


def read_stl(p):
    data = open(p, 'rb').read()
    if data[:5] == b'solid' and b'facet' in data[:400]:
        v = re.findall(rb'vertex\s+(\S+)\s+(\S+)\s+(\S+)', data)
        return np.array(v, float).reshape(-1, 3, 3)
    n = np.frombuffer(data[80:84], np.uint32)[0]
    rec = np.frombuffer(data[84:84 + 50 * n], dtype=np.dtype([('n', '<f4', 3), ('v', '<f4', (3, 3)), ('a', '<u2')]))
    return rec['v'].astype(float)


def export_groups(scad, colors, defs):
    groups = []
    with tempfile.TemporaryDirectory() as td:
        for i, c in enumerate(colors):
            stl = os.path.join(td, f'{i}.stl')
            cmd = ['openscad', '-q', '-o', stl, '-D', f'GROUP="{c}"'] + sum([['-D', d] for d in defs], []) + [scad]
            subprocess.run(cmd, capture_output=True, text=True)
            if os.path.exists(stl) and os.path.getsize(stl) > 100:
                groups.append((read_stl(stl), np.array([float(x) for x in c.strip('[]').split(',')][:3])))
    return groups


def view_basis(el, az):
    el, az = np.radians(el), np.radians(az)
    eye = np.array([np.cos(el) * np.cos(az), np.cos(el) * np.sin(az), np.sin(el)])  # towards viewer
    right = np.cross([0, 0, 1], eye); right /= np.linalg.norm(right)
    up = np.cross(eye, right)
    return right, up, eye


def raster(groups, el, az, size, ss=2, bg=(255, 255, 255)):
    W = size * ss
    right, up, eye = view_basis(el, az)
    allv = np.concatenate([g[0].reshape(-1, 3) for g in groups])
    P = np.stack([allv @ right, allv @ up], 1)
    lo, hi = P.min(0), P.max(0); ctr = (lo + hi) / 2; span = (hi - lo).max() * 1.08
    scale = W / span
    img = np.empty((W, W, 3)); img[:] = np.array(bg) / 255
    zb = np.full((W, W), -np.inf)
    light = np.array(-0.35 * right + 0.6 * up + 0.75 * eye); light /= np.linalg.norm(light)
    for tris, col in groups:
        nrm = np.cross(tris[:, 1] - tris[:, 0], tris[:, 2] - tris[:, 0])
        nrm /= np.linalg.norm(nrm, axis=1, keepdims=True) + 1e-12
        nrm *= np.sign(nrm @ eye + 1e-12)[:, None]            # two-sided: face the viewer
        shade = 0.30 + 0.60 * np.clip(nrm @ light, 0, 1) + 0.10 * (nrm @ eye)
        sx = ((tris @ right) - ctr[0]) * scale + W / 2
        sy = W / 2 - ((tris @ up) - ctr[1]) * scale
        sz = tris @ eye
        for k in range(len(tris)):
            x, y, z = sx[k], sy[k], sz[k]
            x0, x1 = max(int(x.min()), 0), min(int(x.max()) + 1, W - 1)
            y0, y1 = max(int(y.min()), 0), min(int(y.max()) + 1, W - 1)
            if x1 < x0 or y1 < y0: continue
            gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + .5, np.arange(y0, y1 + 1) + .5)
            d = (y[1] - y[2]) * (x[0] - x[2]) + (x[2] - x[1]) * (y[0] - y[2])
            if abs(d) < 1e-9: continue
            a = ((y[1] - y[2]) * (gx - x[2]) + (x[2] - x[1]) * (gy - y[2])) / d
            b = ((y[2] - y[0]) * (gx - x[2]) + (x[0] - x[2]) * (gy - y[2])) / d
            c = 1 - a - b
            m = (a >= -1e-6) & (b >= -1e-6) & (c >= -1e-6)
            if not m.any(): continue
            zz = a * z[0] + b * z[1] + c * z[2]
            sub = zb[y0:y1 + 1, x0:x1 + 1]
            m &= zz > sub
            sub[m] = zz[m]
            img[y0:y1 + 1, x0:x1 + 1][m] = np.clip(col * shade[k], 0, 1)
    # soft outline from depth discontinuities
    edge = np.zeros((W, W), bool)
    fin = np.isfinite(zb); zf = np.where(fin, zb, zb[fin].min() - 50 if fin.any() else 0)
    for dy, dx in ((0, 1), (1, 0)):
        dz = np.abs(zf - np.roll(np.roll(zf, dy, 0), dx, 1))
        edge |= dz > 1.5
    img[edge] *= 0.55
    im = Image.fromarray((img * 255).astype(np.uint8))
    return im.resize((size, size), Image.LANCZOS)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('inputs', nargs='+')
    ap.add_argument('--colors', default='')
    ap.add_argument('-D', action='append', default=[])
    ap.add_argument('--views', default='25,-60;15,120')
    ap.add_argument('--title', default='')
    ap.add_argument('--size', type=int, default=800)
    ap.add_argument('--stl', action='store_true', help='inputs are file.stl:#rrggbb ... out.png')
    a = ap.parse_args()
    out = a.inputs[-1]
    if a.stl:
        groups = []
        for spec in a.inputs[:-1]:
            f, h = spec.rsplit(':', 1)
            groups.append((read_stl(f), np.array([int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)])))
    else:
        groups = export_groups(a.inputs[0], a.colors.split('|'), a.D)
    if not groups: sys.exit('nothing rendered')
    views = [tuple(map(float, v.split(','))) for v in a.views.split(';')]
    ims = [raster(groups, el, az, a.size) for el, az in views]
    th = 50 if a.title else 0
    sheet = Image.new('RGB', (a.size * len(ims), a.size + th), 'white')
    for i, im in enumerate(ims): sheet.paste(im, (i * a.size, th))
    if a.title:
        try: font = ImageFont.truetype('DejaVuSans.ttf', 26)
        except OSError: font = ImageFont.load_default()
        ImageDraw.Draw(sheet).text((20, 12), a.title, fill=(20, 20, 20), font=font)
    sheet.save(out); print('wrote', out)


if __name__ == '__main__':
    main()
