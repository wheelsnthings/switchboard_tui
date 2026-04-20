# {{PROJECT_NAME}}

Created: {{CREATED_DATE}}
Project type: `machine_retrofit`

This project is for reverse engineering a machine system and building a replacement path for its hardware, software, or controls.

Start with this simple workflow:
- register source material
- create an extraction batch when you need structured source analysis
- record experiments
- create findings when something is validated
- build a context packet before asking AI a focused technical question

Subsystems are tracked through `data/metadata/subsystems.json`.
Reuse existing subsystem names when possible so findings, experiments, and sources stay filterable at scale.

Additional technical registries live in `data/metadata/`:
- `components.json`
- `boards.json`
- `protocols.json`
- `signals.json`
- `machine-platforms.json`

Use them when a record or source clearly belongs to a specific hardware or protocol slice.

Advanced tools are available when you need them:
- chunk large technical sources
- curate extracted data into `data/curated/`
- create hypotheses for ideas that still need proof
- build evidence-based replacement design notes
