# Solder fume extractor: design (awaiting approval)

Concept viewer: https://claude.ai/artifact/Ev1co31awrgv9pqqmEw7x5 (source: `solder_fume_extractor/concept_viewer.html`)

## Intent
A compact, cordless bench fume extractor for hand soldering. It pulls fumes away from the joint through a swappable
activated-carbon pad. It runs from 2 × 18650 (2S), charges over USB-C, and has its speed set by the existing PWM board's knob
(the pot has a switch). It is a soft rounded pod that looks finished, can be aimed by hand, and is serviceable without tools.

## Parts the user has
| Part | Size | Status |
|---|---|---|
| Fan, 12 V | 60 × 60 × 25, 4 × M3 holes at 50 mm centres | user answer |
| PWM board HW-687, pot B100K with switch | board 30 × 24, 15 tall without knob; bushing M7 × 0.75, hex nut 10 AF × 1.8, shaft Ø6 knurled | web listings, confirmed by the user |
| Type-C boost charger, set to 2S | 37.0 × 18.0, USB-C at one end, CR/OK LEDs | listing |
| MT3608 boost to 12 V (blue, solder pads, no holes) | 36 × 17 × 6.25, trimpot on top | web listings, confirmed by the user |
| 2S BMS HX-2S-JH10 (8 A) | 40 × 17 × 3.5 | web listing, confirmed by the user |
| 2 × 18650 as a 2S pack (nickel strip) | Ø18.5 × 65 (69 if protected) | user |
| Neodymium magnets | Ø4 × 2 mm, 8 or more | user |
| Carbon pad | 10 mm sheet cut to 60 × 60 | user |

Power: cells → BMS → charger BAT and MT3608 IN → 12 V → PWM board → fan. The MT3608 idles at about 1–2 mA (about a month to flat; the BMS protects the cells).

## Goals / non-goals / anti-goals
- Goals: head aims from −15° to +45° in 15° clicks, tool-free filter swap from the front, every base part in its own located
  pocket so it is positioned flush, hidden fan wire, PETG on the Kobra 2 Neo with no supports where possible.
- Non-goals: HEPA, ducting, mains power.
- Anti-goals: loose rattling parts, a head that droops, the wire getting pinched by the hinge, printed threads that strip.

## Approaches (user picked B)
- A: slide-in cassette from the top.
- **B (picked):** magnetic front grill, so the filter swaps from the front at any tilt.
- C: fixed tower. No aiming, top-heavy.

## Decided by the user
- Magnets: Ø4 × 2, 8 or more → 4 magnet-to-magnet pairs at the grill corners.
- Fasteners: large ones printed (hinge M12 axle + cap knobs, lid M6 screws); fan stays on metal M3 self-tappers.
- Fan wire: through the hollow hinge.
- **Thread test print first**, before any body part.

## Architecture
1. **Base** (84 × 95 × 34, printed upright) with an open bottom; a **bottom lid** with 4 × printed M6 screws.
2. **Two yoke arms**, separate parts, each held by 2 locating pins + 2 × M3 from inside the base. The right arm has an internal 5 × 3 mm wire channel that meets a hole in the base top.
3. **Head**: rear shell + fan + front frame (one part) with 4 magnet pockets; rear exhaust slots.
4. **Grill + pad holder** (one part): hex grill, a 60 × 60 × 10 pad pocket, 4 magnet pockets.
5. **Hinge** (×2): a printed hollow axle (hex flange captured inside the head wall, M12 × 1.75 outside thread, 5 mm bore), a 24-tooth
   rosette between the head boss and the arm face, and a printed knurled **cap knob** (closed end) that clamps the arm. The right axle has a 70° side window inside the arm, so the
   wire goes head → axle bore → window → arm channel → base. The window spans the full tilt range, so the wire only bends and never pinches.
6. **Base pockets**, each with locating ribs and fitted to its part:
   - Cells: two saddles per cell + a lid rib presses the pack down (foam pad optional).
   - Charger: rear right, USB-C face flush with the outside of the rear wall; two Ø1.5 LED windows above it.
   - MT3608: pocket 36.6 × 17.6, two snap hooks (it has no mounting holes); its trimpot reachable through a hole in the lid (set 12 V once).
   - PWM board: front right, pocket 30.6 × 24.6 on standoffs that set the pot shaft on the knob-hole axis; M7 bushing hole Ø7.4 through the front wall, nut recess 10.4 AF × 2.0 deep so the nut sits flush.
   - BMS: pocket 40.6 × 17.6 on the end of the cell pair.

## Fits (from memory `fdm-fit-design-spec`)
| Interface | Fit |
|---|---|
| Magnets | pocket Ø4.2, depth 2.05 → face flush ±0.05, CA glue, polarity mark on the part |
| Grill to head | locating lip 0.25 per side (stops sideways slip); the magnets pull it home |
| Hinge axle in head | hex flange in a hex pocket, +0.15 per side, pressed |
| Axle in arm bore | 12.4 bore (0.2 per side), rotates |
| Printed threads | M12 × 1.75 and M6 × 1.0, ISO profile, clearance chosen from the test coupon (0.15 / 0.25 / 0.35 radial) |
| PCB pockets | 0.3 per side + ribs; snap hook ε ≤ 2 % where a board needs holding down |
| Arms to base | 2 × Ø3 pins snug (0.1) + 2 × M3 self-tap |
| Fan | 4 × M3 × 30 self-tapping (hole 2.5) |

## Thread test coupon (first print)
One plate, about 15 minutes: an M12 × 1.75 male stub and three nut rings (radial clearance 0.15 / 0.25 / 0.35, marked by 1/2/3 notches),
plus an M6 × 1.0 bolt with the same three tapped blocks. The user screws each one and reports the clearance that turns freely without wobble;
the model takes that value as `thread_clr`.

## Deliverables
`solder_fume_extractor/fume_extractor.scad` (parametric, `PART=` selector, threads module), STLs under `stl/`, a run of
`tools/validate_stl.py`, rendered views sent to the user, and the viewer updated with the real geometry.

## Left to the builder
Rib layout, exact shell split radii, snap-hook placement, the dimensions of the wire window.
