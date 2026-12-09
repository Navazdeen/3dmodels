# Aari pattern scale + gear set: design

Date: 2026-12-09
Folder: `projects/aari_pattern_scale/`
Printer: Anycubic Kobra 2 Neo, 220 × 220 × 250 mm build volume, 0.4 mm nozzle,
260 °C hotend max (source: [Anycubic store page](https://store.anycubic.com/products/kobra-2-neo),
Kobra 2 Neo user manual V1.2 on wiki.anycubic.com).

## Intent and the why

The owner does aari embroidery and marks every design on the cloth with a
pen, pencil or chalk, traced along a ruler or stencil, before stitching.
They want one small printed tool that lets them **generate** designs, not a
stencil crammed with fixed motifs. In their words: "dynamic shapes creator
which can help us create repeated pattern", "in small space lot of
creativity can take place", "limited by creativity". It must also remember
that "this is drawn first onto the cloth, so a shape which can't be drawn is
waste".

So every feature is a **system** (choose size, count, spacing, mirror)
rather than one shape, and every feature must be traceable with a pen or
chalk tip on fabric.

## Goals

- One ruler-sized scale (part 1) carrying seven pattern systems (below).
- A separate gear set (part 2): a toothed ring plus wheels with pen holes
  that draw looping, mandala-style curves.
- Everything traceable on cloth with the owner's own pen or chalk, and the
  compass pivoting on a sewing pin.
- Fits the Kobra 2 Neo bed in one print per part, and prints flat without
  supports.

## Non-goals

- The bead loader. That's a separate project, parked by the owner
  (memory: aari-bead-loader-findings).
- Printing designs onto cloth, transfer paper workflows, digital pattern
  software.
- Motif libraries: the mango and leaf windows are the only fixed motifs.

## Anti-goals (failure even if it "works")

- A feature that can't actually be traced on cloth: slots narrower than the
  tip, sharp inside corners, islands that fall out of a cut-out.
- A crowded stencil of fixed shapes. The owner rejected "blindly put
  everything".
- Lines landing off where the edge is because the tool is thick or the tip
  can't reach the cloth.

## Constraints

- **No hardware without confirmation** (repo rule). Confirmed: a standard
  sewing pin as the compass pivot, plus a fingertip dimple as the pin-free
  alternative ("Both"). Nothing else is confirmed. In particular, no pins
  for holding the gear ring, no rubber feet and no magnets.
- **No guessing** (repo rule). Pen tip, chalk tip and pin diameters are
  unmeasured. They come from the owner's calipers via the CAD-style
  measurement page (memory: cad-style-measurement-input). Until then every
  size that depends on them is a named parameter, not a number.
- Single-material PLA, 0.4 mm nozzle, 0.2 mm layers (builder may use finer
  layers for the gears).
- No external OpenSCAD libraries without the owner's confirmation. Write the
  involute gear module in-repo under `common/openscad/`.

## Approaches considered

1. **One ruler-sized "pattern engine" plus a separate gear set (picked).** All
   seven systems on one 200 × 80 mm piece, so there's one thing to carry and
   hold. The gears are separate so the ring can be about 120 mm and patterns
   up to about 9–10 cm.
2. **A kit of three small pieces** (border strip, rosette disc, curve card).
   Easier to hold, but easy to lose and three prints. Not picked.
3. **Gear ring built into the scale.** Nothing extra to carry, but the 80 mm
   width caps patterns at about 6 cm and the window eats the divider's
   space. The owner picked a separate ring.

Earlier and rejected: a fixed-motif stencil ("doesn't make sense, has lot of
flaws" applied to shape-only stencils; the owner asked for innovation over
quantity).

## Part 1: the scale (owner-approved layout, sizes are my calls unless noted)

Outline about 200 × 80 mm (my call; the owner said "you decide best
optimized way"). The top edge is straight. The bottom edge is the graduated
curve. The right end is the wave edge. The left end is straight.

Thickness 2.5 mm (my call). **The scale is used from both faces**, because
mirrored pairs come from turning it over. So every tracing edge and slot wall
gets a **symmetric double bevel**, 45° from each face down to a land of
about 0.8 mm centred in the thickness. The tip reaches the cloth at the edge
whichever face is down (my call; the builder may tune the land). Labels are
engraved 0.4 mm deep on face A only, text height at least 3 mm (my call).
With face B up they read mirrored, which is accepted. The divider index marks
and ruler ticks are cut through or engraved on both faces so they're usable
either way up. Print face A down on the bed.

Parameters from measurement:
- `tip_d`: the owner's **fine pen** tip (measured 1.0 mm, so w = 1.3 mm).
  **Holes and slots are sized for the fine pen** (owner decision 2026-12-09,
  after measuring pencil 2.0 mm: pencil-sized holes would let the pen wobble).
  The pencil (2.0 mm) joins the chalk (2.0 mm) on edges: `edge_d = max(pencil_d, chalk_d)`.
  Chalk is used along the outer edges, the mango and leaf windows, the
  graduated curve and the wave edge, so those must stay at least as wide
  as the chalk point (the builder checks this against the measured chalk
  size).
- `pin_d`: sewing pin shank diameter.
- `clr`: tip clearance, starting at 0.3 mm (my call, to be set by the test
  coupon).
- Pen hole and slot width: `w = tip_d + clr`.

The seven systems:

1. **Compass strip.** A pivot hole (`pin_d` plus clearance) with a fingertip
   dimple next to or around it, then pen holes of diameter `w` every 5 mm
   from r = 5 to 80 mm, labelled every 10 mm. This draws any circle in 5 mm
   steps.
2. **Dot grids.** A square lattice and a triangular lattice, both 5 mm pitch
   (my call), holes of diameter `w`. Each grid has at least 3 rows so the
   last row can sit over already-marked dots to step and repeat over any
   area. Used kolam/rangoli style: mark the dots, then join them freehand.
3. **Arc set.** Half-circle slots of width `w` at r = 6, 10 and 14 mm
   (owner-seen), sharing a centre hole. Each slot is a half circle, so there
   are no islands. Flip the scale for full circles, scallops and petals.
4. **Mango and leaf windows.** About 25 mm mango and 16 mm leaf (my call).
   The scale is symmetric to flip, so the same window gives mirrored pairs.
   Inside corners are rounded to at least `w/2`.
5. **Divider wheel.** A centre hole with a petal window of about 20 mm
   reaching outward (my call), and two rings of index marks: 16 divisions
   (22.5°) and 12 divisions (30°). Together these cover 3, 4, 6, 8, 12 and
   16-petal rosettes. Turn the scale about the centre, line the next mark up
   with a reference line drawn once on the cloth, and trace again.
6. **Graduated curve edge.** The bottom edge, with curvature rising
   steadily from nearly flat at one end to tight at the other (a clothoid or
   log-spiral-like curve, my call). Numbered marks every 15 mm (1–7 or more).
   Tracing between any two numbers, flipping and tracing again gives a
   petal, leaf or neckline of any size. This edge also covers necklines and
   sleeve curves.
7. **Wave edge.** The right end, scallop wave about 8 mm wavelength and 2 mm
   amplitude (my call), with step notches so borders repeat evenly.

Also: a cm ruler along the top edge (labels 0–18 cm), two border slots of
width `w` parallel to the top edge (10 and 15 mm in, owner-seen), and
repeat-step notches along the curved edge.

## Part 2: gear set

The owner said "Yes, include it now" and a separate ring. All numbers are my
calls for the builder to verify by a test print.

- **Ring:** internal involute gear, 96 teeth, module 1 (96 mm pitch
  diameter), outer diameter about 120 mm, 3 mm thick, flat and stiff. A
  wide, smooth rim to hold down with the left hand. No pins or anchors,
  since those need confirmation.
- **Wheels:** external involute gears of 30, 36, 40, 45 and 52 teeth, the
  same module. Lobe counts against the 96-tooth ring are 96/gcd: 16, 8, 12,
  32 and 24. Each wheel has pen holes of diameter `w` at several offsets on
  a spiral from near the centre to near the rim, plus a finger notch.
- Wheels and ring thick enough not to ride over each other on soft fabric.
  The builder sets the thickness and checks the backlash on the test print.
- Tooth count engraved on each wheel.

## Test print before the real parts

One small coupon (my call):
- A row of pen holes and short slot segments at `tip_d` + 0.1/0.2/0.3/0.4/0.5
  mm, to find `clr`.
- Pin holes at `pin_d` + 0.1/0.2/0.3 mm.
- A short chamfered edge, to check the line lands at the edge.
- A 2-wheel gear-mesh sample (a ring segment plus a small wheel) to check
  meshing at module 1.

The owner traces on real cloth with their own pen and chalk and reports
back. Then the real parts are printed.

## Build order (my call)

1. The in-repo involute gear module plus the scale and gear models, fully
   parametric, rendered on placeholder values marked "unmeasured". These are
   for review only, not printing.
2. The test coupon, built from the owner's measured values.
3. The owner traces with the coupon on cloth. Set `clr`, re-render and
   validate, then release parts 1 and 2.

## Measurements the owner will provide (CAD-style page)

- Pen tip diameter, chalk tip diameter (and any pencil they use).
- Sewing pin shank diameter.
These are entered on an interactive drawing page with a "Save for Claude"
button, per the established workflow.

## Left to the builder

- Exact curve equations (graduated edge, mango and leaf outlines), within
  the intents above.
- Packing the seven systems into the outline without crowding, and the
  label wording.
- Chamfer depth, gear thickness, involute module implementation, and
  pressure angle (20° default).
- Test structure (follow the repo's existing geometry-check pattern) and
  running `common/tools/validate_stl.py` on all STLs.
- Release and upload follow the copyparty release layout (memory:
  copyparty-release-upload).
