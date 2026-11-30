# UPS charge-indicator bezel v1.1

A snap-on front casing for the battery voltage / charge display board (backlit
segment LCD + stacked double USB-A) fitted to the lower front of a Sesto Dx 600 UPS.
It clips onto the board's top and bottom edges. The board's two screws stay as
they are, and **no hardware is added**.

Status: **modelled and checked in software, not printed yet.** All board sizes come
from photos with a ruler (about ±2 mm), so **print the fit frame first.**

**Measure one thing before printing:** the free space between the board's top edge and
the UPS body above it. The top wall plus the hooks' outward flex need **2.7 mm**. The
photos suggest about 3 mm, which leaves almost no margin.

- Design: [design.md](design.md) · Plan: [plan.md](plan.md)
- Interactive 3D viewer: `ups_bezel.html`. Pull it apart, cut through it, measure.
- Release (STLs, viewer, zip, checksums): `release/v1.1/`, also on copyparty
  `/stl/ups_charge_indicator/v1.1/` (v1.0 is kept there too).

**v1.1:** every feature that rises from the face plate now has a 45° chamfer at its root for strength:
- posts: 1.5 mm flare;
- window frame: 1.0 mm skirt;
- inside corner between the walls and the face: 1.0 mm.

The top-middle post moved to (29.5, 3.4) to clear a hook slit.

## Print list (PLA, Kobra 2 Neo, no supports)

| File | Orientation | Notes |
|---|---|---|
| `fit_frame.stl` | Face rim on the bed | Print first, about 40 min. Same walls, hooks, ribs and screw pocket as the bezel, without the face |
| `bezel.stl` | Face down on the bed | 92.6 × 32.1 × 16.6 mm. Matte black suits the UPS |

Settings: 0.2 mm layers, 3 walls, 20 % infill, no supports, no brim needed.
The only overhangs are the four hook catches (1.1 mm).

## Fitting

1. Line the bezel up over the board, USB opening over the USB ports.
2. Press it straight on. The four hooks (two on the top edge, two on the bottom)
   click in behind the board, and four posts inside rest on the board's front. The
   right screw head slides into an open pocket in the right end wall.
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
- **`test_assembly.py`.** Pressing the bezel and the fit frame straight on must not run into the USB stack, the LCD, the screw heads or the solder joints. Every hook slit must stay open up to the beam root. Every post, the window frame and the wall-to-face corner must have its root chamfer.

Print checks: `asm.py ups_bezel.scad --print --walls 1.2` and
`common/tools/validate_stl.py`. They find no overhang except the catches. The thinnest walls are 0.8 mm (catches, pry notch) and 1.0 mm at the rounded corners (`validation_report.json`).

## Known limits

- The hook slits show as thin lines on the top and bottom faces.
- A 0.25 mm sliver of board shows beside the right end of the LCD.
- The posts rest on bare-looking board spots picked from a photo. If one lands on a part, move it in `posts`.
- The window top edge clears the top digits at 45° by only 0.25 mm. That rests on assumed numbers (digit top 6.5 mm down, LCD 9.0 mm high). Read it from above on the real print.
- The walls rest on the UPS face all round. That assumes the wires from the top-right pads go straight back into the UPS. If they run along the face, the wall will pinch them.
