# Project Tools

This project is organized for technical retrofit work.

Daily-use mental model:
- `raw` = original source material
- `extracted` = work in progress
- `curated` = cleaned technical knowledge you trust more
- `experiments` = what you tested
- `findings` = what you believe is true enough to rely on
- `hypotheses` = ideas that still need proof

Recommended daily workflow:
- Register source material into `data/raw/` before treating it as part of the evidence set.
- Record tests and observations in `research/experiments/`.
- Create findings when evidence is strong enough to support a conclusion.
- Build a context packet before asking AI a focused subsystem question.

Advanced conventions:
- Use `data/extracted/` for intermediate extraction results and `data/chunks/` for chunk workspaces.
- Promote durable technical knowledge into `data/curated/`, `research/findings/`, and `system/`.
- Record unverified models in `research/hypotheses/`.
- Keep replacement design work in `replacement/` and tie it back to evidence.
- Preserve source ids and relative paths when summarizing or extracting from raw material.
