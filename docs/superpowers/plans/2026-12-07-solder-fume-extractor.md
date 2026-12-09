# Solder Fume Extractor Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Printable OpenSCAD model of the option-B fume extractor, preceded by a thread test coupon.
**Architecture:** One parametric `fume_extractor.scad` (with a `PART=` selector) plus `threads.scad` (ISO metric threads as a radial height-map polyhedron). STLs go to `stl/`, are checked by `tools/validate_stl.py` and `tests/check_parts.py`, and get rendered views.
**Tech Stack:** OpenSCAD 2021.01 (STL export), Python (trimesh, from the `walkie-case` conda env) for checks.
**Spec:** `docs/superpowers/specs/2026-12-07-solder-fume-extractor-design.md`

## Global Constraints
- PETG, Kobra 2 Neo, 0.4 nozzle; walls ≥ 1.2, overhangs ≤ 45° or bridges ≤ 20 mm; print orientation is baked into each STL (bed at z=0).
- Fits come from memory `fdm-fit-design-spec`; thread clearance `thread_clr` defaults to 0.25 radial until the coupon result arrives.
- Magnets Ø4×2: pocket Ø4.2 × 2.05. Fan 60×60×25, holes at 50 mm centres, M3 self-tap holes 2.5.
- Boards: HW-687 30×24 (M7×0.75 bushing, nut 10 AF × 1.8), MT3608 36×17×6.25, charger 37×18, BMS HX-2S-JH10 40×17×3.5, 2 × 18650 Ø18.5×65.

## Review Focus
1. Thread coupon nuts must actually thread onto their stubs: check the internal thread is open at both ends and the stub has a lead-in chamfer.
2. Fan wire path continuity: the axle window must overlap the arm channel over the full −15…+45° tilt range (check in the assembly).
3. Each board pocket must clear its board by its fit value, and each hold-down finger must stop 0.3 mm above the component.
4. The head must not hit the base anywhere in the tilt range (check the swing radius in the assembly).
5. Base and head print orientations must have no unsupported ceilings (base prints top-down, head back-down).

### Task 1: Threads library + thread test coupon
**Files:** create `solder_fume_extractor/threads.scad`, `solder_fume_extractor/thread_test.scad`, `tests/check_parts.py`
**Interfaces:** `metric_thread(d, pitch, length, clr=0, internal=false, lead=true)`, solid; the internal version is a cutter grown by `clr`.
- [ ] Coupon: an M12×1.75 stub (Ø20 base) + 3 hex nuts (19 AF × 8) at clr 0.15/0.25/0.35 with 1/2/3 notches; an M6×1 stub + 3 blocks (12 × 12 × 8) at the same clearances.
- [ ] `check_parts.py`: every STL loads watertight; the coupon bbox fits 180×180; each nut bore minimum radius > the stub's major radius − thread depth.
- [ ] Export, validate, commit.

### Task 2: Head + grill
**Files:** `solder_fume_extractor/fume_extractor.scad` (PART head/grill), STLs.
- [ ] Head 82×82×45 pod, back-down print; opening 63.3 r4.25; front recess 74.5 × 3 with 4 magnet pockets at (±32.8, ±32.8); 4 fan bosses (±25) Ø7 with Ø2.5 holes; rear exhaust slots inside r28; side axle holes Ø12.4 (teardrop) + hex pockets 17.3 AF × 4.5; rosette rings (24 teeth, h 1) on the side bosses; wire groove on the right inner wall; finger scoop at the top.
- [ ] Grill: plate 74 × 74 × 3 r6 with hex holes; pad cage 62.8 outer × 10, wall 1.2; 4 magnet pockets; printed face-down.
- [ ] Checks + validate + commit.

### Task 3: Hinge (axle, knob) and arms
- [ ] Axle: flange 17 AF × 4.3, smooth Ø12 × 14.85, M12 thread × 10, bore 5, window ±55° at 165°, axial 9.35–13.35.
- [ ] Knob Ø24 × 14, 16 knurls, internal M12 11 deep with a cone roof.
- [ ] Arms R/L: 8 thick, foot 32 × 8, boss r12 at z 48, bore 12.4, teeth offset 7.5°, tenon 16×4, 2 × Ø2.5 screw holes; the right arm has a 4 × 3 channel down to the tenon.
- [ ] Checks + commit.

### Task 4: Base shell, electronics tray (lid), M6 screws
- [ ] Shell 110 × 100 × 36, top-down print, teardrop top edge; tenon slots + M3 holes; the right slot carries the wire hole; front U-notch for the pot with a nut recess; rear U-notch + counterbore for USB-C; LED pipe holes Ø1.9; 4 M6 corner bosses with printed internal threads; hold-down fingers over each component.
- [ ] Tray/lid 3 thick, flush in the shell bottom: cell saddles, BMS pocket, charger pocket + end stop, MT3608 posts + trimpot slot, PWM standoffs, filler tongues for both notches, M6 countersunk holes, recesses for the feet.
- [ ] Printed M6 countersunk screw ×4.
- [ ] Checks (pocket clearances, finger gaps) + commit.

### Task 5: Assembly check, renders, viewer
- [ ] Assembly PART with a tilt parameter; check head–base clearance at −15/0/15/30/45°; render the views once the renderer is available; update the concept viewer with the real STLs.
