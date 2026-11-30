# UPS charge-indicator bezel v1.0

A snap-on front casing for the battery voltage / charge display board (backlit
segment LCD + stacked double USB-A) fitted to the lower front of a Sesto Dx 600 UPS.
It clips onto the board's top and bottom edges. The board's two screws stay as
they are, and **no hardware is added**.

Status: **modelled and checked in software, not printed yet.** All board sizes come
from photos with a ruler (about ±2 mm), so **print the fit frame first.**

- Design: [design.md](design.md) · Plan: [plan.md](plan.md)
- Interactive 3D viewer: `ups_bezel.html`. Pull it apart, cut through it, measure.
- Release (STLs, viewer, zip, checksums): `release/v1.0/`, also on copyparty
  `/stl/ups_charge_indicator/v1.0/`.

## Print list (PLA, Kobra 2 Neo, no supports)

| File | Orientation | Notes |
|---|---|---|
| `fit_frame.stl` | Face rim on the bed | Print first, about 20 min. Same walls, hooks, ribs and screw pocket as the bezel, without the face |
| `bezel.stl` | Face down on the bed | 92.6 × 32.1 × 16.6 mm. Matte black suits the UPS |

Settings: 0.2 mm layers, 3 walls, 20 % infill, no supports, no brim needed.
The only overhangs are the four hook catches (1.1 mm).

## Fitting

1. Line the bezel up over the board, USB opening over the USB ports.
2. Press it straight on. The four hooks (two on the top edge, two on the bottom)
   click in behind the board, and four posts inside rest on the board's front.
3. To remove it, put a fingernail or coin in the notch under the bottom edge and lever it off.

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

Print checks: `asm.py ups_bezel.scad --print --walls 1.2` and
`common/tools/validate_stl.py`. They find no overhang except the catches. The thinnest walls are 0.8 mm (catches, pry notch) and 1.0 mm at the rounded corners (`validation_report.json`).

## Known limits

- The hook slits show as thin lines on the top and bottom faces.
- A 0.25 mm sliver of board shows beside the right end of the LCD.
- The posts rest on bare-looking board spots picked from a photo. If one lands on a part, move it in `posts`.
