# UPS charge-indicator bezel v1.0 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A one-piece snap-on front bezel (plus a fit-test frame) for the display/USB board on the Sesto Dx 600 UPS, released with a 3D viewer to copyparty.

**Architecture:** One OpenSCAD assembly `ups_bezel.scad` with the asm.py `parts`/`checks`/`report` tables. It includes `params.scad` (every photo-measured number), `board.scad` (reference board, screws and UPS face as `hw_` parts) and `bezel.scad` (bezel and fit frame). `common/skills/openscad/scripts/asm.py` exports, clash-checks, orients for printing and builds the viewer. The release folder and uploader copy `~/umote/release/`.

**Tech Stack:** OpenSCAD, asm.py (+ numpy/manifold3d, installed on demand), `common/tools/validate_stl.py`, bash/curl.

**Spec:** `projects/ups_charge_indicator/design.md`

## Global Constraints

- PLA, Kobra 2 Neo, 0.4 nozzle, no supports; bezel prints face down (`print=x180`-style so the face is on the bed).
- Coordinates: origin = PCB top-left on its front face; x right, y down → modelled as -y, z out of the board (UPS face at z = -1.6 - `gap_back`).
- No added hardware. The two existing board screws are reference `hw_` parts only.
- Photo sizes are the defaults, all in `params.scad`: PCB 88.2 × 28.3 × 1.6, gap_back 1.5, USB x 4.4–19.6 y 1.8–17.4 h 13, LCD block x 32.4–81.6 y 5.0–26.0 h 9, view x 39.2–81.6 y 5.0–25.8, pin rows x 50–72 (y 0.5–3.5 and 26.5–28.3), screws Ø7.6 @ (26.4, 9.8) and Ø7.5 @ (85.6, 7.8), pads x 77–88 y 0–2.
- Bezel: 0.3 edge clearance, 1.6 walls, 2.0 face skin, face 13.5 above PCB front, 4 corner radius, 1.2×45° face chamfer, window = view + 0.5 with 45° chamfer, USB opening + 0.4 with 0.8 lead-in, hooks 0.8 catch / 1.4 thick / 6 wide / slit to the face at top x 25, 42 and bottom x 25, 80, pry notch at the bottom edge.
- No emoji or Unicode glyph icons in the viewer or README.
- Release: `release/v1.0/` = STLs + `viewer.html` + zip + `SHA256SUMS.txt`; copyparty `/stl/ups_charge_indicator/v1.0/`, delete-then-PUT, password from `~/umote/.secret` line 1, never printed.

## Review Focus

1. Board wider than the photo estimate (the 84 vs 88 discrepancy): the fit frame must show it immediately → the fit frame carries the full outline and all 4 hooks (Task 3 check).
2. Hooks landing on through-hole legs or the wire pads behind the board → check hook footprints against the keep-out boxes (Task 2 check rows).
3. Digits hidden when read from 45° above → window chamfer check (Task 2 report row: sight line from the top LCD row edge at 45° clears the bezel).
4. Top wall + hook deflection hitting the UPS upper body (about 3 free above the board) → report the wall + deflection height (Task 2).
5. Re-uploading a changed file leaves a renamed duplicate on copyparty → uploader deletes first and SHA-checks (Task 4).

---

### Task 1: Reference board and assembly skeleton

**Files:**
- Create: `projects/ups_charge_indicator/params.scad`, `board.scad`, `ups_bezel.scad`, `check.sh` (copy of `bench_drill_press/v3/check.sh` pointed at `ups_bezel.scad`)

**Interfaces:**
- Produces: modules `hw_pcb()`, `hw_usb()`, `hw_lcd()`, `hw_screws()`, `hw_pins()` (LCD pin rows, USB legs and wire pads behind the board, 1.2 deep), `hw_ups_face()`; params named as in Global Constraints (`pcb=[88.2,28.3,1.6]`, `gap_back`, `usb_box=[x0,x1,y0,y1,h]`, `lcd_box`, `view_box`, `pin_rows`, `screw_l=[x,y,d]`, `screw_r`, `pads`); parts ids `hw_pcb, hw_usb, hw_lcd, hw_screws, hw_pins, hw_face`.

- [ ] Step 1: Write `ups_bezel.scad` with the parts table holding only the hw_ parts and checks `["hw_usb","hw_pcb","touch"]`, `["hw_lcd","hw_pcb","touch"]`, `["hw_screws","hw_face","touch"]`.
- [ ] Step 2: Run `bash check.sh`. Expected: FAIL (modules undefined).
- [ ] Step 3: Implement params + board modules (screw heads 2.0 tall; screw shank through the PCB into the face).
- [ ] Step 4: Run `bash check.sh`. Expected: `check.sh: PASS`.
- [ ] Step 5: Commit `ups bezel: reference board model`.

### Task 2: Bezel

**Files:** Create `bezel.scad`; modify `ups_bezel.scad` (add part `bezel`, `print=x180`).

**Interfaces:** Produces `bezel()`, `bezel_body()` (outer minus cavity, no openings), `hooks()`; params `wall, clr, skin, face_z, hook=[catch,t,w]`, `hook_x_top=[25,42]`, `hook_x_bot=[25,80]`.

- [ ] Step 1: Add checks: `["bezel","hw_usb",">=",0.3]`, `["bezel","hw_lcd",">=",0.3]`, `["bezel","hw_screws",">=",0.3]`, `["bezel","hw_pins",">=",0.3]`, `["bezel","hw_pcb","touch"]` (posts + hooks seat), `["bezel","hw_face",">=",0]`; report rows: hook strain % (`1.5*t*catch/L^2*100`), free height above board needed (`wall+clr+catch`), window sight-line margin at 45°.
- [ ] Step 2: Run `bash check.sh`. Expected: FAIL (no bezel).
- [ ] Step 3: Implement the shell per Global Constraints: rounded-rect body with face chamfer; cavity = PCB + clr; display window with 45° chamfer; USB opening with lead-in; 4 slit hooks with 45° entry ramps and flat 0.8 catches at z = -1.6 - 0.1; 4 posts down to the PCB front at bare corners (x≈2 and 86, y≈24; x≈24, y≈26 — clear of parts); 0.1 crush ribs on the end walls; right-screw pocket; pry notch.
- [ ] Step 4: Run `bash check.sh`. Expected: PASS; report strain < 1.5 %, sight-line margin ≥ 0.
- [ ] Step 5: Commit `ups bezel: snap-on shell`.

### Task 3: Fit frame and print checks

**Files:** modify `bezel.scad` (`fit_frame()` = `bezel()` ∩ slab from the UPS face to z = +1.5, i.e. walls, hooks and posts' feet), `ups_bezel.scad` (part `fit_frame`, `print=x180`, offset so it doesn't overlap in the assembly view: `flex=1`).

- [ ] Step 1: Run `python3 ../../common/skills/openscad/scripts/asm.py ups_bezel.scad --print --walls 1.2`. Expected: both STLs exported, watertight, no flat underside > 1 mm² away from the bed except hook catches (0.8 bridge).
- [ ] Step 2: Run `python3 ../../common/tools/validate_stl.py ups_bezel_print/*.stl`. Expected: no FAIL; save as `validation_report.json`.
- [ ] Step 3: Commit `ups bezel: fit frame and print set`.

### Task 4: Viewer, README and release

**Files:** create `README.md`, `release/v1.0/`, `release/upload_to_copyparty.sh` (umote's script with `BASE=http://192.168.31.9:3923/stl/ups_charge_indicator/` and `.secret` read from `~/umote/.secret`); modify the repo `README.md` project list.

- [ ] Step 1: `asm.py ups_bezel.scad --html --title "UPS charge-indicator bezel"` → copy to `release/v1.0/viewer.html`; copy the print STLs as `bezel.stl`, `fit_frame.stl`; zip `ups_charge_indicator_v1.0.zip`; write `SHA256SUMS.txt`.
- [ ] Step 2: README: what to print first, print settings, how to fit and remove it, which params to change after the fit frame.
- [ ] Step 3: `bash release/upload_to_copyparty.sh v1.0`. Expected: every file `201`, every line `ok`.
- [ ] Step 4: Commit `ups bezel v1.0: viewer, README, release`.
