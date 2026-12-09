# Aari pattern scale + gear set

A 200 x 80 mm drawing scale for marking aari designs on cloth (compass, dot
grids, arcs, mango/leaf windows, divider wheel, graduated curve, wave edge)
plus a separate 96-tooth ring and 5 wheels for looping mandala patterns.

- Spec: `docs/superpowers/specs/2026-12-09-aari-pattern-scale-design.md`
- Plan: `docs/superpowers/plans/2026-12-09-aari-pattern-scale.md`
- All sizes: `params.scad`. `MEASURED = false` means pen/pencil/chalk/pin
  sizes are still placeholders: nothing is released until they're measured.
- Tests: `~/.venvs/3dmodels/bin/pytest projects/aari_pattern_scale/tests -v`
  (venv: numpy trimesh shapely networkx scipy rtree pillow pytest).

Measurement page: https://claude.ai/artifact/HF5cN4gy5Qz4jwfsd36Z3g (saves to db doc measurements/tools;
Claude copies it to measured/measurements.json).

Status: coupon v0.1 released (copyparty /stl/aari_pattern_scale/v0.1/); waiting for coupon results before v1.0.
