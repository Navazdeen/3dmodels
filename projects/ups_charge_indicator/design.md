# UPS charge-indicator bezel: design (v1.0)

2026-11-30. Status: draft for the owner's approval.

## Intent

The owner added a battery voltage / charge-% display board (backlit segment
LCD, stacked double USB-A) to the lower front of a Sesto Dx 600 UPS. The
bare PCB is screwed to the UPS face with two Phillips screws. They want a
printed front casing that:

- looks like it belongs on the UPS (dark, soft-cornered, quiet),
- keeps the display easy to read and the USB ports easy to use,
- prints on their Kobra 2 Neo in PLA without supports.

**Anti-goals:** a cover that rattles, that falls off when a USB plug is
pulled, that hides digits when read from above, or that needs new hardware.

## Approaches (owner picked A)

| | Approach | Trade-off |
|---|---|---|
| **A** | **One-piece shell, 4 snap hooks behind the board's top and bottom edges, standoff posts in front** | Firmest; one print; needs ~1.5 mm free behind the board (photos show it) |
| B | Slide-on sleeve on edge rails | No hooks, but the right screw head, its spring and the top-right pads block the slide |
| C | Friction ribs only | Simplest, but can loosen on a USB pull |

Mounting: snap onto the PCB edges (owner's choice). The board's two screws
stay as they are. **No added hardware.**

## Board as measured from the photos (ruler; about ±2 mm until calipered)

Origin = PCB top-left corner, x to the right, y down, z out of the board.

| Feature | Value |
|---|---|
| PCB | 88.2 × 28.3 × 1.6 |
| Gap PCB back → UPS face | about 1.5–2 (through-hole legs and right screw spring in it) |
| USB-A stack body | x 4.4–19.6, y 1.8–17.4, stands 13 proud |
| LCD + backlight block | x 32.4–81.6, y 5.0–26.0, stands about 9 proud |
| LCD visible area | x 39.2–81.6, y 5.0–25.8 |
| LCD pin rows (top / bottom) | x 50–72, y 0.5–3.5 and y 26.5–28.3 |
| Left screw head | Ø 7.6 at (26.4, 9.8) |
| Right screw head | Ø 7.5 at (85.6, 7.8): overhangs the right edge by about 1 |
| Wire pads | x 77–88, y 0–2 (wires leave from the back) |
| Free space above board to the UPS's upper body | about 3 |

## Design

- **Shell**: outer about 93 × 33 in plan, 4 mm corner radius, face 13.5
  above the PCB front. Walls 1.6 wrap the PCB edges (0.3 clearance) and
  reach back to the UPS face. 2.0 face skin. Face edge has a 1.2 × 45°
  chamfer (prints cleanly on the bed; a round would need support).
- **Display window**: sized to the visible area + 0.5, chamfered 45°
  outward from the LCD up to the face, so digits stay readable from above
  and from the side. Window sits 0.5 in front of the LCD.
- **USB opening**: socket outline + 0.4, with 0.8 × 45° lead-in. Socket face
  ends about 0.5 behind the shell face, so plug bodies sit fully outside.
- **Retention**: 4 cantilever hooks cut from the top and bottom walls by
  slits running to the face (about 14 mm beams, 1.4 thick, 6 wide):
  catch 0.8 behind the PCB back, 45° entry ramp. Peak strain about 0.8 %,
  well inside PLA's limit. Positions avoid the LCD pins, wire pads and
  USB legs: top x ≈ 25 and 42, bottom x ≈ 25 and 80.
- **No rattle**: 4 standoff posts from the face land on bare PCB (corners
  clear of parts) and hold the board against the hooks; 0.1 interference
  ribs on the end walls take side play.
- **Clearances**: a pocket in the right end wall for the right screw head;
  the shell is hollow over the left screw head.
- **Removal**: a pry notch under the bottom edge for a fingernail or coin.
- **Print**: face down, no supports, PLA (matte black suggested to match the UPS),
  0.2 layers, 3 walls.
- **Fit frame first**: a 3 mm-deep slice of the shell's back (walls, hooks,
  posts, outline) checks the outline, hooks and screw pocket in about
  15 minutes before the full print.

## Parametric

Every board number above is a variable in `params.scad`, so caliper values
(or fit-frame results) change one file.

## Deliverables and release

`projects/ups_charge_indicator/`: `params.scad`, `bezel.scad`, `stl/`
(`bezel.stl`, `fit_frame.stl`), `viewer.html` (3D viewer with the board
modelled), validation report, README.

Release follows `~/umote/release/`: a version folder with the STLs,
`viewer.html`, a zip and `SHA256SUMS.txt`, uploaded to copyparty at
`/stl/ups_charge_indicator/v1.0/` (own subfolder, since `/stl/` holds
umote's versions), delete-then-PUT, checked against the sums.

## Calls I made (owner to check)

- Face 13.5 proud so the USB stack ends just inside it.
- 45° display chamfer instead of a straight window.
- Hook positions and the 0.8 catch.
- Release folder name `/stl/ups_charge_indicator/v1.0/`.

## Left to the builder

Exact rib and post sizes, chamfer details, and how the viewer models the board.
