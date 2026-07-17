# Knowledge Categories

This folder contains governed knowledge. Categories below are the initial set and can be adjusted as the team refines ownership.

## Categories

- `assets`: machines, utilities, rooms, tools, building systems.
- `maintenance`: maintenance history, procedures, parts, and related logs.
- `operations`: production and operational process records.
- `marketing`: ads, campaigns, performance history.
- `sales`: quotes, customer history, sales materials.
- `shipping`: inbound/outbound shipping records.
- `finance`: bookkeeping, invoices, budgets, reports.
- `training`: training modules, onboarding, certifications.
- `shared_library`: cross-department references.
- `legacy_imports`: raw legacy data pending classification.

## Rules

- Use entity folders with stable IDs (see `03_system/schemas/ENTITY_SCHEMAS.md`).
- Logs belong in `logs/` and follow `YYYY-MM-DD__short-summary.md`.
- Raw files stay raw; summaries go in logs or summaries.
