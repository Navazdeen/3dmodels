# Working rules for this repo

- Ask questions with the AskUserQuestion tool: multiple choice, recommended
  option first and labelled "(Recommended)". No open-ended questions in chat.
- Never add hardware (bolts, rods, bearings, springs, magnets...) to a design
  without the owner's explicit confirmation.
- Never download or use an external skill without the owner's confirmation.
- Layout: one folder per model under `projects/`; shared OpenSCAD modules,
  guideline skills and tools under `common/` (see README.md).

## No guessing, no assumptions
Every factual claim (hardware pinouts, chip capabilities, API availability,
library behaviour, product features) must come from a source that was actually
read in this session: datasheets, vendor docs, source code, or official
reference pages. Name the source next to the claim.

- If a fact cannot be verified, say "unverified" and either research it or ask
  the user. Never present a guess as fact, and never fill gaps from memory.
- Community libraries and blog posts can be wrong (example: the
  ESP32S3_SUPERMINI_PINOUT library mislabels S3 flash pins). Cross-check
  them against a primary source before relying on them.

## Tooling notes
- OpenSCAD skill (vendored from mitsuhiko/agent-stuff, approved by the owner):
  `.claude/skills/openscad/`. In headless containers, wrap preview scripts
  with `xvfb-run -a`.
