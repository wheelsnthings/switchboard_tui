# Ingestion Workflow

Purpose: define how files enter governed knowledge.

## Flow

1. Drop files into `04_inbox/to_classify`.
2. Identify the target entity or create it.
3. Create a companion summary doc if the source is complex (spreadsheets, reports).
4. Move the source file into the correct entity folder (`docs` or `raw`).
5. Log the action in `logs/` and include references.
6. Record the batch in `03_system/logs/INGESTION_LOG.md`.
7. Update `03_system/logs/LAST_INGESTED.md`.
8. Run `03_system/index/reindex.ps1`.

## Safety

- Do not auto-move without confirmation.
- If unsure, keep the file in `04_inbox/in_review` and note the question.
