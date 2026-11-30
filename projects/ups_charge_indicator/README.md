# UPS charge-indicator bezel v1.2

A snap-on front casing for the battery voltage / charge display board (backlit
segment LCD + stacked double USB-A) fitted to the lower front of a Sesto Dx 600 UPS.
It clips onto the board's top and bottom edges. The board's two screws stay as
they are, and **no hardware is added**.

Status: **v1.1 was printed and snapped on, but its openings were 2–5 mm off.** v1.2 uses the
owner's caliper readings, entered on the measurement page `measure.html` and saved in
`measured/measurements/board.json`. `test_measurements.py` checks that `params.scad` still matches them.

**Measure one thing before printing:** the free space between the board's top edge and
the UPS body above it. The top wall plus the hooks' outward flex need **2.7 mm**. The
photos suggest about 3 mm, which leaves almost no margin.

- Design: [design.md](design.md) · Plan: [plan.md](plan.md)
- Interactive 3D viewer: `ups_bezel.html`. Pull it apart, cut through it, measure.
- Release (STLs, viewer, zip, checksums): `release/v1.2/`, also on copyparty
  `/stl/ups_charge_indicator/v1.2/` (v1.0 and v1.1 are kept there too).
- Measurement page (click a dimension on the drawing, type the caliper value): `measure.html`.

**v1.2 (caliper fit):**
- The board is 84.0 × 28.5, not 88.2 × 28.3. The v1.1 cavity let it slide 4.8 mm sideways, which with the photo-guessed positions put the USB and LCD off-centre in their openings.
- USB at x 6.0–19.7, LCD lit area at x 38.0–75.0, screws at (25.5, 8.5) and (79.0, 8.5).
- The USB sticks out 10.5, not 13, so the face comes down from 13.5 to 11.5. The bezel is 2 mm slimmer, and the USB sits 1 mm inside the face so a plug's moulding still lets it seat.
- The right screw head now sits inside the cavity: the thick right wall and its pocket are gone (all walls 1.6).
- The window stops 2.3 above the LCD block's bottom edge to hide its pin strip (lit area bottom taken as 24.2: the measured 26.5 includes the strip).
- Window flare 1.4 on all sides (41°: the slimmer face leaves 1.6 above the land). The USB lead-in is dropped along its top edge, where it would have left a knife edge.
- Hook at the bottom right moved from x 80 to x 76, clear of the cavity corner. Right post moved to (80, 24). The top post keeps a 1.0 root flare (not 1.5) to stay 0.46 from the LCD.

**v1.1:** every feature that rises from the face plate now has a 45° chamfer at its root for strength:
- posts: 1.5 mm flare;
- window frame: 1.0 mm skirt;
- inside corner between the walls and the face: 1.0 mm.

The top-middle post moved to (29.5, 3.4) to clear a hook slit.

## Print list (PLA, Kobra 2 Neo, no supports)

| File | Orientation | Notes |
|---|---|---|
| `fit_frame.stl` | Face rim on the bed | Print first, about 40 min. Same walls, hooks, ribs and screw pocket as the bezel, without the face |
| `bezel.stl` | Face down on the bed | 87.8 × 32.3 × 14.6 mm. Matte black suits the UPS |

Settings: 0.2 mm layers, 3 walls, 20 % infill, no supports, no brim needed.
The only overhangs are the four hook catches (1.1 mm).

## Fitting

1. Line the bezel up over the board, USB opening over the USB ports.
2. Press it straight on. The four hooks (two on the top edge, two on the bottom)
   click in behind the board, and four posts inside rest on the board's front. Both
   screw heads sit inside the cavity.
3. To remove it, put a fingernail or coin in the notch under the bottom edge and lever it
   off. Each catch has a 30° release face, so a firm pull makes the hooks flex out rather than snap.

The fit frame's first snap is the real test of the hooks. Their roots bend across
the print layers, which is PLA's weak direction. If a hook cracks, tell Claude: the
beams can be made longer or thinner.

## What the fit frame tells you, and what to change

All numbers are in `params.scad`. Change them there, then run `bash check.sh`.

| What you see | Change |
|---|---|
| Frame won't go over the board (too tight end to end or top to bottom) | `pcb` (width, height), or `clr` up by 0.1–0.2 |
| Board rattles side to side | `rib = [0.4, 0.1]` (adds 0.1 of grip at each end) |
| Hooks don't click in behind the board | `gap_back` is less than 1.5: set it to what you measure |
| The frame's top wall hits the UPS body above the board | Tell Claude. The hooks need about 3 mm of space above the board's top edge to flex |
| The USB or display isn't centred in the opening | `usb_box` / `lcd_box` / `view_box` (x from the board's left edge, d down from its top edge) |

## Checks

`bash check.sh` runs:
- **Clash and clearance checks.** The bezel stays at least 0.3 mm from the USB stack, the LCD, the screw heads and the pins/legs behind the board. It touches the board only at its posts and ribs, and sits on the UPS face.
- **Design asserts.** Hook strain must stay under 1.5 % for PLA. The 45° sight line from the top digits must clear the window edge.
- **`test_catches.py`.** All four hooks must reach behind the board, on both the bezel and the fit frame.
- **`test_assembly.py`.** Pressing the bezel and the fit frame straight on must not run into the USB stack, the LCD, the screw heads or the solder joints. Every hook slit must stay open up to the beam root. Every post, the window frame and the wall-to-face corner must have its root chamfer. The face keeps 0.8 of solid around the USB opening.
- **`test_measurements.py`.** `params.scad` must match every caliper value marked measured.
- **Design assert.** The window flare must stay under 45° (no overhang face down).

Print checks: `asm.py ups_bezel.scad --print --walls 1.2` and
`common/tools/validate_stl.py`. They find no overhang except the catches. The thinnest walls are 0.8 mm (pry notch), 0.89 mm where a hook slit's round end meets the face chamfer, and 1.0 mm at the rounded corners (`validation_report.json`).

## Known limits

- The hook slits show as thin lines on the top and bottom faces.
- A 0.25 mm sliver of board shows beside the right end of the LCD.
- The posts rest on bare-looking board spots picked from the fit photo: (2.4, 24), (27, 24), (29.5, 3.4), (80, 24). If one lands on a part, move it in `posts`.
- Not measured, placed from the fit photo: LCD pin rows (x 47–66), USB legs and the wire pads behind the board. Hooks keep clear of them.
- The window's bottom edge (lit area bottom taken as 24.2) is estimated from the photo. If it cuts into the "100%" digits, raise `view_box[3]`.
- Light from the LCD still leaks out through the hook slits on the top face (v1.1 photo). Not fixed in v1.2.
- The window top edge clears the top digits at 45° by only 0.25 mm. That rests on the digit top being 6.5 mm down (not measured). Read it from above on the real print.
- The walls rest on the UPS face all round. That assumes the wires from the top-right pads go straight back into the UPS. If they run along the face, the wall will pinch them.
