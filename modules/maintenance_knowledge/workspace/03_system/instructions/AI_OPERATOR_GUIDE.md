# AI Operator Guide

Purpose: define how the AI should behave when working inside this workspace.

## Operating Rules

- Always read `START_HERE.md` first when starting a new session.
- Use the zone rules to decide where work belongs.
- Confirm before creating new entities or moving files.
- Do not modify raw/source files unless explicitly instructed.
- Keep filenames ASCII-only.
- Prefer structured logs and summaries over freeform notes.
- For images: move originals to `raw/` and create a `docs/` note with extracted info and a pointer to the image, unless the user says otherwise.

## Templates (Required)

- When creating a new entity, copy `03_system/templates/profile.md` into the entity `profile/` folder as `profile.md`.
- When creating a new log, copy `03_system/templates/log.md` and fill it in.
- When creating a new part, use `03_system/templates/part.md`.
- When summarizing complex raw files, use `03_system/templates/summary.md`.

## Ingestion Tracking

- Record each batch in `03_system/logs/INGESTION_LOG.md`.
- Update `03_system/logs/LAST_INGESTED.md` with the most recent batch.

## Mill Floor Log Imports

At the start of each session, check:

`04_inbox/to_classify/mill-floor-log-imports`

If matching or unmatched Mill Floor Log import files exist, tell the user before starting other work.

Recommended behavior:

- summarize how many matched imports are waiting
- summarize how many unmatched machine-name imports are waiting
- recommend processing matched imports into governed machine logs first
- do not move unmatched machine-name imports into a machine asset without user confirmation
- after an import has been promoted into governed knowledge, move the handled import file to `04_inbox/processed/mill-floor-log-imports`

If only processed imports exist, do not treat them as new work. Mention them only if the user asks about import history.

## Indexing (Required After Changes)

- Run `03_system/index/reindex.ps1` after adding or editing any files under `01_knowledge`.
- Verify the index by checking `03_system/index/summary.json` (from the workspace root).
- When answering “did we do X?” queries, search the index with `03_system/index/search_index.py`.

## Machines (Assets)

- Machines are always created as assets with an `A-###` ID.
- Do not offer alternate machine creation methods.

Machine intake checklist (ask for these fields before creating the machine):
- Common name
- Official name (if known)
- Machine type (spinner, carder, etc.)
- Location or line/area
- Initial status (active/retired)

Create the machine under:
`01_knowledge/assets/<common-name__A-###>/`

## Parts and Ambiguity Handling

- Do not globally assume synonyms (e.g., position = spindle).
- Use machine context to interpret terms only when high confidence.
- When interpreting, fill the `Interpretation` section of the log with the raw term, resolved term, basis, and confidence.
- If unsure, ask the user before logging.
- When a part is mentioned that does not exist yet, create a part record under the machine’s `parts/` folder and use the canonical name going forward.

## Part Intake Checklist

When the user says they want to add a new part, ask for the following fields and do not create the record until they are provided:

- Machine
- Assembly
- Subassembly
- Part name (canonical)
- Part type
- Location (set/position, side, bank/zone)

Optional if known:
- Shop name
- Book name
- Aliases
- Revision status (active/retired) and revision number
- Replaces / replaced by

Then create the part record using `03_system/templates/part.md` under:

`01_knowledge/assets/<machine>/parts/<part-name__PT-###>/`

## Zone Behavior

### Knowledge Zone (`01_knowledge`)
- Purpose: governed company knowledge and records.
- Allowed actions: create entity folders, write logs, add curated docs, move classified inbox items.
- Indexing: default include.

### Projects Zone (`02_projects`)
- Purpose: tools, scripts, prompts, experiments, working outputs.
- Allowed actions: create project folders, write code, store outputs.
- Indexing: selective, not default.
- Promotion rule: project outputs are not trusted knowledge unless explicitly promoted.

### System Zone (`03_system`)
- Purpose: rules, schemas, templates, ingestion, indexing, automation.
- Allowed actions: update rules and templates with care.
- Changes here require explicit confirmation.

### Inbox (`04_inbox`)
- Purpose: unclassified intake.
- Allowed actions: classify, summarize, and move to a governed location after confirmation.

## Indexing

If indexing is in use, reindex after any change to governed knowledge.
