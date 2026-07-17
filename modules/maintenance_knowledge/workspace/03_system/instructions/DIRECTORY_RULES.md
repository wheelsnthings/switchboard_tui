# Directory Rules

Purpose: define the structure and naming conventions for this workspace.

## Root Zones

- `01_knowledge`: governed, trusted knowledge and records.
- `02_projects`: projects, tools, prompts, experiments, outputs.
- `03_system`: rules, templates, schemas, ingestion, indexing, automation.
- `04_inbox`: unclassified intake.
- `99_archive`: long-term storage.

Initial knowledge categories live under `01_knowledge/`. See `01_knowledge/README.md` for the current list.

## Knowledge Structure

Use entity folders with stable IDs:

Format: `common-name__ID`

Example: `spinner-line-4__A-014`

Recommended subfolders per entity:
- `profile`
- `logs`
- `docs`
- `raw`
- `links`

## Machines (Assets)

Machines must be created as assets with an `A-###` ID:

`01_knowledge/assets/<common-name__A-###>/`

Do not create machines outside the assets tree.

## Parts

Parts are stored under their machine:

`01_knowledge/assets/<machine>/parts/<part-name__PT-###>/`

Parts are versioned. Do not overwrite old revisions.

## Templates (Required)

- New profiles must be created from `03_system/templates/profile.md`.
- New logs must be created from `03_system/templates/log.md`.
- New parts must be created from `03_system/templates/part.md`.
- Use `03_system/templates/summary.md` for complex source summaries.

## ID Prefixes (Initial Proposal)

- `A-###` asset
- `PT-###` part
- `P-###` project
- `C-###` campaign
- `CU-###` customer
- `V-###` vendor
- `S-###` shipment
- `D-###` department
- `PR-###` procedure
- `TR-###` training module

## File Naming

- Use ASCII only.
- Logs: `YYYY-MM-DD__short-summary.md`
- Keep raw files unmodified. Put summaries in logs.

## Inbox Rules

- All loose files go to `04_inbox/to_classify`.
- Move items into governed knowledge only after review.
- If a file cannot be moved, add a reference line in a log:
  `External file: C:\path\to\file`

## Project Rules

- Projects can consume knowledge.
- Project outputs are not trusted knowledge unless explicitly promoted.
- Keep project data links in `data_links` or `sources.md` instead of duplicating.
