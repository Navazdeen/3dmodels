# Aari Pattern Scale + Gear Set Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Printable OpenSCAD models of the 200 × 80 mm aari pattern scale (7 pattern systems) and a separate gear set (96T ring + 30/36/40/45/52T wheels), preceded by a measurement page and a fit-test coupon.

**Architecture:** All sizes live in `params.scad`. Shared geometry goes in `common/openscad/`: a stepped double-bevel cutter and an involute gear module. `curves.scad` returns point lists for the graduated curve, mango, leaf, petal and wave. `scale.scad`, `gears.scad` and `coupon.scad` each take a `PART=` selector and emit the part in print orientation (face A on the bed, z = 0). Python tests (pytest + trimesh) check echoed values and exported STLs.

**Tech Stack:** OpenSCAD 2021.01 (installed at /usr/bin/openscad; no `roof()`, no textmetrics). Python 3.12 in a project venv `~/.venvs/3dmodels` with numpy, trimesh, shapely, networkx, scipy, rtree, pillow, pytest (none of these are installed system-wide).

**Spec:** `docs/superpowers/specs/2026-12-09-aari-pattern-scale-design.md`

## Global Constraints

- Printer Kobra 2 Neo: bed 220 × 220 mm, 0.4 nozzle, PLA, 0.2 mm layers. Every STL's XY extent must be ≤ 210 × 210 mm.
- No hardware except a standard sewing pin as the compass pivot. No other pins, feet or magnets.
- No external OpenSCAD libraries. Gear and bevel code is written in-repo.
- Unmeasured values are placeholders flagged in `params.scad` (`MEASURED = false`). No STL is released or uploaded while `MEASURED == false`.
- Holes and slots are sized for pen/pencil only: `tip_d = max(pen_d, pencil_d)`, `w = tip_d + clr`, `clr = 0.3` until the coupon sets it.
- Chalk is used on outer edges, windows, the graduated curve and the wave edge. Each must be ≥ `chalk_d + clr` wide where a chalk tip enters.
- Scale: 200 × 80 mm outline, `t = 2.5`. Double bevel 45° from each face to a centred land `land = 0.8`. Labels engraved 0.4 deep on face A only, text ≥ 3 mm. Ruler ticks and divider marks are on both faces.
- Compass: pivot hole `pin_d + 0.2` with a fingertip dimple (Ø6, 0.8 deep, face A). Pen holes Ø`w` every 5 mm from r = 5 to 80.
- Dot grids: square and triangular, pitch 5 mm, holes Ø`w`, ≥ 3 rows each.
- Arcs: half-circle slots of width `w`, r = 6/10/14 mm, shared centre hole.
- Mango ≈ 25 mm, leaf ≈ 16 mm, divider petal ≈ 20 mm. Divider marks: 16 × 22.5° and 12 × 30° (24 distinct angles).
- Graduated curve: curvature rising monotonically along the bottom edge, numbered marks every 15 mm of arc length. Wave edge on the right end: wavelength 8 mm, amplitude 2 mm, with step notches.
- Ruler 0–18 cm along the top edge. Border slots of width `w` at 10 and 15 mm in from the top edge.
- Gears: module 1, 20° pressure angle. Ring 96 internal teeth, OD ≈ 120, `t_ring = 3.0`. Wheels 30/36/40/45/52 teeth, `t_wheel = 2.4`. Pen holes Ø`w` on a spiral (radial step 3 mm, angle step 40°), from r = 3 to (root radius − 2.5). Tooth count engraved. Lobes = 96/gcd(96, z) = [16, 8, 12, 32, 24].
- Minimum web between any two cuts, or between a cut and an edge, is `min_web = 1.2` (3 perimeters at 0.4).
- Release goes to copyparty `/stl/aari_pattern_scale/vX.Y/` (STLs, viewer.html, zip, SHA256SUMS.txt). Never upload to the `/stl/` root. Password is `~/umote/.secret` line 1, never printed.

## Review Focus

1. **FDM holes print undersize:** a Ø`w` hole made with low `$fn` is a polygon inscribed in the circle. Pen holes must be circumscribed so the smallest opening is still ≥ `w`. (Test added in Task 2.)
2. **Webs vanish when the measured pen tip is large:** at 5 mm pitch, a big `w` can leave < 1.2 mm of plastic between compass or grid holes. `params.scad` must assert `5 - w >= min_web`. (Task 1.)
3. **Islands:** any cut that closes on itself (arcs, windows) would drop a loose piece. Every part must be exactly one body. (Tasks 6–8.)
4. **Features colliding in the packed layout:** two systems placed too close, or a cut too near the outline. Check the mid-thickness section for hole-to-hole and hole-to-edge distance ≥ `min_web`. (Task 7.)
5. **Wheel pen holes eating the tooth root:** the outermost spiral hole must stay ≥ 2.5 mm inside the root circle. (Task 8.)

---

### Task 1: Project scaffold, venv, params and test helpers

**Files:**
- Create: `projects/aari_pattern_scale/params.scad`, `projects/aari_pattern_scale/tests/conftest.py`, `projects/aari_pattern_scale/tests/test_params.py`, `projects/aari_pattern_scale/README.md`
- Modify: `README.md` (add the project line under `projects/`)

**Interfaces:**
- Produces, in `params.scad`:
  - `MEASURED = false`; `pen_d = 0.7`, `pencil_d = 0.7`, `chalk_d = 2.0`, `pin_d = 0.6` (all placeholders); `clr = 0.3`
  - `tip_d = max(pen_d, pencil_d)`; `w = tip_d + clr`
  - `t = 2.5`; `land = 0.8`; `min_web = 1.2`; `pitch = 5`; `bed = 210`
  - `scale_size = [200, 80]`; `t_ring = 3.0`; `t_wheel = 2.4`; `gear_m = 1`; `ring_z = 96`; `wheel_z = [30, 36, 40, 45, 52]`
  - `assert(pitch - w >= min_web, "pen holes too big for 5 mm pitch")`
- Produces, in `conftest.py`:
  - `scad_echo(exprs: list[str], include="params.scad", defs: dict = {}) -> list[float | list]`
  - `export_stl(scad: str, part: str, defs: dict = {}) -> trimesh.Trimesh` (cached per `(scad, part, defs)`, writes to `stl/`)
  - `mid_section(mesh, z: float | None = None) -> shapely.MultiPolygon` (section at mid-thickness by default)

- [ ] **Step 1:** Create the venv: `python3 -m venv ~/.venvs/3dmodels && ~/.venvs/3dmodels/bin/pip install numpy trimesh shapely networkx scipy rtree pillow pytest`. Check with `~/.venvs/3dmodels/bin/python -c "import trimesh, shapely, pytest"` (no output means OK).
- [ ] **Step 2:** Write `test_params.py`:
  - `test_derived_width`: `scad_echo(["w", "tip_d"]) == [1.0, 0.7]`
  - `test_lobes`: `scad_echo(["[for (z = wheel_z) ring_z / gcd_(ring_z, z)]"]) == [[16, 8, 12, 32, 24]]`
  - `test_web_assert_fires`: `scad_echo(["w"], defs={"pen_d": 4.0})` raises (OpenSCAD reports the assert)
- [ ] **Step 3:** Run `~/.venvs/3dmodels/bin/pytest projects/aari_pattern_scale/tests/test_params.py -v`. Expected: FAIL (no params.scad).
- [ ] **Step 4:** Write `params.scad` (include a recursive `function gcd_(a, b)`) and `conftest.py`. `scad_echo` follows the pattern in `projects/ups_charge_indicator/test_measurements.py`: write a temp .scad that includes params and echoes `"V", expr`, run `openscad -o x.echo`, parse. An assert failure shows as `ERROR: Assertion` in stderr, and it raises `RuntimeError`.
- [ ] **Step 5:** Run the tests. Expected: 3 passed.
- [ ] **Step 6:** Commit: `git add projects/aari_pattern_scale README.md && git commit -m "aari scale: scaffold, params, test helpers"`.

### Task 2: Double-bevel cutter and edge (`common/openscad/double_bevel.scad`)

**Files:** create `common/openscad/double_bevel.scad`, `projects/aari_pattern_scale/tests/test_bevel.py`, `projects/aari_pattern_scale/tests/bevel_sample.scad`

**Interfaces:**
- Produces:
  - `module bevel_cut(t, land, dz=0.2)`: children = a 2D cut shape S. It stacks `linear_extrude(dz)` layers of `offset(delta = b(z)) S`, with `b(z) = max(0, |z - t/2| - land/2)` (45°, so the grow equals the distance from the land). It spans z = −0.01 … t + 0.01.
  - `module bevel_body(t, land, dz=0.2)`: the same stack with `offset(delta = -b(z))`, for the outer outline.
  - `function circ_r(r, fn) = r / cos(180 / fn)`: the circumscribed radius used for every pen and pin hole.

- [ ] **Step 1:** Write `bevel_sample.scad`: a 20 × 20 `bevel_body` minus `bevel_cut` of a Ø`w` circle (made with `circ_r`, `$fn = 24`) at the centre. Write `test_bevel.py`:
  - `test_land_width`: the section at z = t/2 has an interior ring whose minimum distance from the hole centre is ≥ w/2 − 0.01
  - `test_face_opening`: the hole radius at z = 0.1 and at z = t − 0.1 ≥ w/2 + (t/2 − land/2 − 0.1) − 0.1, and the two are equal within 0.05 (symmetric)
  - `test_outer_bevel`: the outer square at z = 0.1 is smaller than at z = t/2 by ≥ 2 × 0.75 mm on each axis
  - `test_one_body`: `len(mesh.split(only_watertight=False)) == 1` and `mesh.is_watertight`
- [ ] **Step 2:** Run it. Expected: FAIL (module missing).
- [ ] **Step 3:** Implement the three items above in `double_bevel.scad`.
- [ ] **Step 4:** Run it. Expected: 4 passed.
- [ ] **Step 5:** Commit: `git commit -m "common: stepped double-bevel cutter"`.

### Task 3: Involute gear module (`common/openscad/involute_gear.scad`)

**Files:** create `common/openscad/involute_gear.scad`, `projects/aari_pattern_scale/tests/test_gear_profile.py`

**Interfaces:**
- Produces:
  - `function gear_points(z, m, pa=20, backlash=0.1, steps=8) -> [[x,y],...]`: a closed external involute profile. Addendum `m`, dedendum `1.25m`, root fillet omitted. `backlash` thins each tooth by that amount at the pitch circle.
  - `module gear2d(z, m, pa=20, backlash=0.1)`: `polygon(gear_points(...))`
  - `module ring2d(z, m, od, pa=20, backlash=0.1)`: `circle(d=od)` minus an internal profile (addendum and dedendum swapped, i.e. an external gear of z teeth with addendum `1.25m`, dedendum `m`, grown by backlash)
  - `function pitch_r(z, m) = m * z / 2`; `function root_r(z, m) = pitch_r(z, m) - 1.25 * m`

- [ ] **Step 1:** Write `test_gear_profile.py`. Export a 2D-extruded sample (`linear_extrude(1) gear2d(30, 1)` and `ring2d(96, 1, 120)`) and sample the mid-section outline radius versus angle:
  - `test_tooth_count_external`: the number of radius peaks above `pitch_r` is 30
  - `test_tips_and_roots`: the max radius is within 0.05 of 15 + 1, and the min radius within 0.05 of 15 − 1.25
  - `test_tooth_count_ring`: the inner outline of the ring has 96 peaks (measured toward the centre), and its min radius is within 0.05 of 48 − 1
  - `test_mesh_distance`: a 30T wheel at centre distance `pitch_r(96,1) - pitch_r(30,1)` = 33 mm, rotated through 0–12° in 1° steps, never overlaps the ring (intersection area < 0.01 mm²) and always leaves a gap < 0.4 mm at the contact side
- [ ] **Step 2:** Run it. Expected: FAIL.
- [ ] **Step 3:** Implement. Involute point at roll angle u: `r_b*(cos u + u sin u), r_b*(sin u − u cos u)` with `r_b = pitch_r*cos(pa)`. Half tooth angle at pitch = `90/z − backlash_angle/2 + inv(pa)`, where `inv(a) = tan(a) − a` (radians). Clip each flank between `root_r` and the tip radius. Mirror for the other flank. Repeat z times.
- [ ] **Step 4:** Run it. Expected: 4 passed.
- [ ] **Step 5:** Commit: `git commit -m "common: in-repo involute gear module"`.

### Task 4: Curves (`curves.scad`)

**Files:** create `projects/aari_pattern_scale/curves.scad`, `projects/aari_pattern_scale/tests/test_curves.py`

**Interfaces:**
- Produces (all point lists in mm, closed shapes counter-clockwise):
  - `function grad_curve(len=190, k0=0.002, k1=0.08, n=200)`: an open polyline whose curvature rises linearly with arc length from k0 to k1 (clothoid, built by integrating heading). Starts at the origin heading +x.
  - `function grad_marks(len=190, step=15)`: `[[x, y, heading, number], ...]` every 15 mm of arc length, numbered from 1
  - `function mango(L=25)`, `function leaf(L=16)`, `function petal(L=20)`: closed outlines with every concave radius ≥ `chalk_d/2 + clr`
  - `function wave(h=64, lambda=8, amp=2)`: an open polyline along +y for the right edge
- [ ] **Step 1:** Write `test_curves.py` (echo the lists through `scad_echo`, include "curves.scad"):
  - `test_grad_monotonic`: curvature sampled from consecutive point triples strictly increases (allowing 1e-4 noise) and ends within 10% of k1
  - `test_grad_marks`: 12 marks for len 190 (15, 30 … 180), with consecutive arc-length gaps of 15 ± 0.1
  - `test_motif_sizes`: the longest dimension of mango is 25 ± 0.5, of leaf 16 ± 0.5, of petal 20 ± 0.5
  - `test_chalk_fit`: the shapely polygon of each motif, eroded by `(chalk_d + clr)/2`, is non-empty and still one piece
  - `test_wave`: the y-span is 64 ± 0.1, the x-span 4 ± 0.1, and there are 8 zero-crossings
- [ ] **Step 2:** Run it. Expected: FAIL.
- [ ] **Step 3:** Implement. The mango is two Béziers (body and curled tip) sampled at 60 points, scaled to L. The leaf and petal are two mirrored quadratic arcs.
- [ ] **Step 4:** Run it. Expected: 5 passed.
- [ ] **Step 5:** Commit: `git commit -m "aari scale: curves (graduated clothoid, mango, leaf, petal, wave)"`.

### Task 5: Measurement page and measured-values hook

**Files:** create `projects/aari_pattern_scale/measure.html`, `projects/aari_pattern_scale/measured/measurements.json` (written from the page), `projects/aari_pattern_scale/tests/test_measurements.py`; modify `params.scad`

**Interfaces:**
- Consumes: `params.scad` names `pen_d`, `pencil_d`, `chalk_d`, `pin_d`, `MEASURED`
- Produces: `measured/measurements.json` = `{"values": {"pen_d":…, "pencil_d":…, "chalk_d":…, "pin_d":…}, "measured": [keys]}`

- [ ] **Step 1:** Load the `artifact-capabilities` and `artifact-design` skills. Build `measure.html` modelled on `projects/ups_charge_indicator/measure.html`: to-scale SVG close-ups of a pen tip, a pencil tip, a chalk point and a pin shank, each with one clickable diameter dimension (inline input: Enter saves, Esc cancels, Tab moves on). It has a `db` capability and a "Save for Claude" button, plus a copyable text fallback. Publish it and give the owner the link.
- [ ] **Step 2:** Write `test_measurements.py`. For each key in `measured`, `scad_echo([key])` equals the JSON value within 0.001. When all four are measured, `MEASURED` echoes true. The test is skipped if the JSON is absent.
- [ ] **Step 3:** After the owner saves, read the values back with ArtifactData. Write the JSON, update `params.scad` (set `MEASURED = true` only when all four are present) and run the test. Expected: PASS. If the owner hasn't measured yet, continue with Tasks 6–8 on placeholders, and record "waiting for measurements" in `README.md`.
- [ ] **Step 4:** Commit: `git commit -m "aari scale: measurement page + measured params"`.

### Task 6: Test coupon (`coupon.scad`)

**Files:** create `projects/aari_pattern_scale/coupon.scad`, `projects/aari_pattern_scale/tests/test_coupon.py`

**Interfaces:**
- Consumes: `bevel_cut`, `bevel_body`, `circ_r` (Task 2); `gear2d`, `ring2d`, `pitch_r` (Task 3); params (Task 1)
- Produces: `coupon.scad` with `PART = "coupon" | "mesh_ring" | "mesh_wheel"`; `clr_steps = [0.1, 0.2, 0.3, 0.4, 0.5]`, `pin_steps = [0.1, 0.2, 0.3]`

- [ ] **Step 1:** Write `test_coupon.py`:
  - `test_coupon_holes`: the mid-section has ≥ 5 + 5 + 3 interior rings. Pen hole min radii match `(tip_d + c)/2` within 0.03 for each c in `clr_steps`, and pin holes match `(pin_d + c)/2`.
  - `test_coupon_labels`: engraved notches 1–5 (one notch per step index) on the face-A edge, counted as notches in the section at z = t − 0.2
  - `test_coupon_one_body_fits`: one body, watertight, XY ≤ 80 × 40
  - `test_mesh_pair`: `mesh_ring` is a 60° segment of `ring2d(96, 1, 120)` with t_ring, and `mesh_wheel` is a 30T wheel with t_wheel. Both watertight.
- [ ] **Step 2:** Run it. Expected: FAIL.
- [ ] **Step 3:** Implement. Lay out a row of pen holes, a row of short slots (8 mm long, the same widths), pin holes, and one straight chalk test edge with the double bevel.
- [ ] **Step 4:** Run it. Expected: 4 passed. Also run `~/.venvs/3dmodels/bin/python common/tools/validate_stl.py projects/aari_pattern_scale/stl/coupon_*.stl`. Expected: no FAIL lines.
- [ ] **Step 5:** Commit: `git commit -m "aari scale: fit-test coupon"`.

### Task 7: The scale (`scale.scad`)

**Files:** create `projects/aari_pattern_scale/scale.scad`, `projects/aari_pattern_scale/layout.scad`, `projects/aari_pattern_scale/tests/test_scale.py`

**Interfaces:**
- Consumes: Tasks 1–4
- Produces:
  - `layout.scad`: named placement vectors `compass_o`, `grid_sq_o`, `grid_tri_o`, `arcs_o`, `mango_o`, `leaf_o`, `divider_o` (each `[x, y]` on face A, origin at the top-left corner, y down into the scale, top edge at y = 0)
  - `scale.scad` with `PART = "scale"`, made of modules `outline2d()`, `compass2d()`, `grids2d()`, `arcs2d()`, `windows2d()`, `divider_cuts()`, `ruler_marks()`, `labels()`

- [ ] **Step 1:** Write `test_scale.py` (export once and share):
  - `test_size`: XY bounds 200 ± 0.5 × ≤ 86 (the curve bulge), z = 2.5 ± 0.01, one body, watertight
  - `test_compass`: 16 pen holes on a line at 5.00 ± 0.02 spacing from the pivot. The pivot hole min radius is `(pin_d + 0.2)/2` ± 0.03.
  - `test_grids`: a square grid of ≥ 15 holes and a triangular grid of ≥ 14 holes. The nearest-neighbour distance is 5.00 ± 0.02 in both.
  - `test_arcs_open`: three arc slots, each a half circle (end-to-end chord = 2r ± 0.1), not closed rings
  - `test_divider`: 24 distinct mark angles from `divider_o`, matching the set {k·22.5} ∪ {k·30} within 0.2°
  - `test_webs` (Review Focus 4): in the mid-section, the distance between any two interior rings is ≥ `min_web`, and from any ring to the exterior is ≥ `min_web`
  - `test_holes_circumscribed` (Review Focus 1): every pen-hole ring's min radius is ≥ w/2 − 0.01
  - `test_both_faces_marked`: ruler ticks are present in the sections at z = 0.2 and z = t − 0.2 (tick notch count 19 for 0–18 cm in each)
  - `test_chalk_edges`: the mango and leaf windows at mid-thickness, eroded by `(chalk_d + clr)/2`, are non-empty
  - `test_remaining_systems`:
    - two border slots of width `w` ± 0.03, centred 10 and 15 mm below the top edge
    - a fingertip dimple (Ø6, 0.8 deep) at the pivot on face A
    - a petal window radiating from `divider_o`, length 20 ± 0.5
    - 12 numbered mark notches along the graduated bottom edge, at the `grad_marks` positions ± 0.2
    - a right-end wave whose profile matches `wave()` ± 0.1, with step notches every 8 mm
- [ ] **Step 2:** Run it. Expected: FAIL.
- [ ] **Step 3:** Implement. Pick layout values so every test passes. Start from the approved sketch (`.superpowers/brainstorm/5181-1796791254/content/scale-engine-v2.html`): compass along the top-left under the ruler, dot grids top-right, arcs, mango and leaf bottom-left, divider on the right, graduated curve as the bottom edge, wave as the right end. Engrave the labels with `text()` at size 3, 0.4 deep, face A only (mirror for print since face A is on the bed).
- [ ] **Step 4:** Run it. Expected: 10 passed. Also run `validate_stl.py projects/aari_pattern_scale/stl/scale.stl`. Expected: no FAIL lines.
- [ ] **Step 5:** Render the views: `~/.venvs/3dmodels/bin/python common/tools/render_views.py projects/aari_pattern_scale/scale.scad projects/aari_pattern_scale/previews/scale.png --colors "[0.91, 0.89, 0.85]" --views "90,0;35,-30"`. Show the PNG to the owner.
- [ ] **Step 6:** Commit: `git commit -m "aari scale: 200x80 pattern scale with 7 systems"`.

### Task 8: Gear set (`gears.scad`)

**Files:** create `projects/aari_pattern_scale/gears.scad`, `projects/aari_pattern_scale/tests/test_gears.py`

**Interfaces:**
- Consumes: Tasks 1–3
- Produces: `gears.scad` with `PART = "ring" | "wheel30" | "wheel36" | "wheel40" | "wheel45" | "wheel52"`; `function spiral_holes(z) -> [[x, y], ...]`

- [ ] **Step 1:** Write `test_gears.py`:
  - `test_ring`: OD 120 ± 0.5, thickness 3.0, 96 inner teeth, one body, XY ≤ 210
  - `test_wheels`: for each z, the teeth count equals z, thickness is 2.4, and the engraved number is present (section at z = t_wheel − 0.2 differs from the mid-section)
  - `test_spiral_clearance` (Review Focus 5): for each z, every hole centre r ≤ root_r(z) − 2.5 − w/2, the innermost r ≥ 3, and hole-to-hole distance ≥ w + min_web
  - `test_wheel_fits_ring`: for each z, the wheel at centre distance 48 − z/2, swept over one tooth pitch, never intersects the ring (reuse the Task 3 sampler)
- [ ] **Step 2:** Run it. Expected: FAIL.
- [ ] **Step 3:** Implement. Add a finger notch on each wheel as a rim cut-out of 8 mm width that doesn't touch the teeth. Use the double bevel on the pen holes only (the teeth are straight walls).
- [ ] **Step 4:** Run it. Expected: 4 passed. Run `validate_stl.py` on all gear STLs. Expected: no FAIL lines.
- [ ] **Step 5:** Render previews of the ring with the 40T wheel in place (`render_views.py --stl`), and show them to the owner.
- [ ] **Step 6:** Commit: `git commit -m "aari scale: gear ring + 5 wheels"`.

### Task 9: Build script, print notes, coupon release (gated on measurements)

**Files:** create `projects/aari_pattern_scale/build.sh`, `projects/aari_pattern_scale/PRINT.txt`, `projects/aari_pattern_scale/viewer.html`, `projects/aari_pattern_scale/make_release.sh`, `projects/aari_pattern_scale/upload_to_copyparty.sh`; modify `README.md`

- [ ] **Step 1:** `build.sh` exports every PART of coupon/scale/gears into `stl/`, runs pytest and `validate_stl.py`, and renders the previews. It exits non-zero on any failure. Run it. Expected: exit 0.
- [ ] **Step 2:** `PRINT.txt`: PLA, 0.2 mm layers (0.12 for the gears), 3 perimeters, face A down, no supports. Then the coupon procedure: trace each hole and slot with your pen and pencil on cloth, report the smallest clearance number that traces cleanly, the pin hole that holds snugly, and whether the 30T wheel turns smoothly in the ring segment.
- [ ] **Step 3:** `viewer.html`: a three.js viewer of all STLs (import map, three@0.187.0 from jsdelivr, OrbitControls), modelled on `projects/solder_fume_extractor/viewer.html`.
- [ ] **Step 4:** `make_release.sh VERSION PARTS...` and `upload_to_copyparty.sh VERSION`, modelled on `projects/ups_charge_indicator/` and `~/umote/release/upload_to_copyparty.sh`. Target `/stl/aari_pattern_scale/vX.Y/`. Refuse to run if `MEASURED == false`.
- [ ] **Step 5:** Once `MEASURED == true`: release v0.1 with the coupon parts only, upload, verify SHA256SUMS, and give the owner the link plus the `PRINT.txt` coupon procedure. Stop and wait for the coupon results.
- [ ] **Step 6:** Commit: `git commit -m "aari scale: build, print notes, release tooling"`.

### Task 10: Apply coupon results, release v1.0

- [ ] **Step 1:** Set `clr` and the pin clearance in `params.scad` from the owner's coupon report. If the gear mesh was tight or loose, adjust `backlash` (default 0.1) in steps of 0.05.
- [ ] **Step 2:** Run `build.sh`. Expected: exit 0.
- [ ] **Step 3:** Show the owner the rendered previews and get an OK before release.
- [ ] **Step 4:** Release v1.0 (scale + ring + 5 wheels), upload, verify, and commit: `git commit -m "aari scale v1.0: coupon-tuned clearances"`.
