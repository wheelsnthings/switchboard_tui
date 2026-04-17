# General Work Module Phase 2

This file records the next practical feature slice for the `general` module after the initial skeleton is in place.

Phase 1 established:
- the `general` module
- project creation
- `basic` and `orchestrator` modes
- `Run AI`
- minimal settings and menus
- a structured blueprint for raw, extracted, and curated project data

Phase 2 should make the module materially more useful for real document-heavy workflows.

---

## Goal

Make the `general` module practical for projects where the user is:
- collecting multiple source documents
- extracting information from them
- organizing the extracted material
- curating that material into a reusable corpus
- returning later in basic mode to ask questions or generate outputs from the curated data

The focus should be on workflow support, not on turning Switchboard into a full document-processing platform.

---

## Core Workflow Model

The module should support a clear staged workflow:

1. `inbox/` or new files arrive
2. source material is registered and moved into `data/raw/`
3. extraction work produces intermediate material in `data/extracted/`
4. curation work promotes cleaned outputs into `data/curated/`
5. later sessions use curated data for direct questions, summaries, and deliverables

Phase 2 features should reinforce that flow explicitly.

---

## Recommended Features

### 1. Register Source

Add a `Register Source` action.

Purpose:
- move or copy newly added files from `inbox/` into `data/raw/`
- optionally normalize file names
- record the source in a project manifest or tracking file
- update `context.md` so the project state reflects what sources exist

Why this matters:
- it gives the project a formal intake step
- it reduces the chance of source files being scattered across the project
- it makes later extraction work more traceable

Minimum viable behavior:
- choose a file from `inbox/` or another selected location
- place it under `data/raw/`
- append a source record somewhere structured

---

### 2. Source Manifest

Add a lightweight source manifest.

Recommended options:
- `data/sources.json`
or
- `docs/references/sources.md`

Preferred first implementation:
- `data/sources.json`

Suggested fields per source:
- `id`
- `fileName`
- `originalLocation` or `sourcePath`
- `ingestedDate`
- `status`
- `notes`

Suggested statuses:
- `raw`
- `extracted`
- `curated`
- `review-needed`

Why this matters:
- the project gains an explicit inventory of source material
- later AI sessions can see what has been loaded and what still needs work
- orchestrator workflows can divide work more reliably

---

### 3. Open Raw Data / Open Extracted Data / Open Curated Data

Add direct project menu actions for:
- `Open Raw Data`
- `Open Extracted Data`
- `Open Curated Data`

These can simply open the relevant folder in the existing browser flow or open a terminal there.

Why this matters:
- it removes friction in document-heavy projects
- it makes the menu more task-oriented
- it reinforces the intended workflow structure visually

This is small but high value.

---

### 4. Create Extraction Batch

Add a `Create Extraction Batch` action.

Purpose:
- create a structured batch folder or task file for a multi-document extraction session
- define which source files are in scope
- define where outputs should go
- make orchestrator-mode extraction less ad hoc

Possible outputs:
- `docs/plans/extraction-batch-YYYY-MM-DD.md`
- `data/extracted/batches/<batch-name>/`
- a manifest entry that groups several sources into one extraction pass

Why this matters:
- orchestrator mode becomes more disciplined
- extraction work gains a repeatable task unit
- multi-source jobs become easier to divide and verify

Minimum viable first version:
- create a batch markdown file with:
  - batch name
  - sources in scope
  - target output folder
  - accuracy notes

---

### 5. Curate Extracted Data

Add a `Curate Extracted Data` workflow.

Purpose:
- promote selected extraction outputs from `data/extracted/` into `data/curated/`
- rename or normalize them if needed
- optionally update the source manifest status

Why this matters:
- the curated corpus becomes an explicit output of the workflow
- later basic-mode sessions have a known clean data area to rely on
- the project stops depending on intermediate extraction artifacts forever

Minimum viable first version:
- choose an extracted file or folder
- move or copy it into `data/curated/`
- mark corresponding source entries as curated if applicable

---

### 6. Context Updates For Source State

Strengthen `context.md` usage so it reflects source-processing progress.

At minimum, update these fields more intentionally:
- `Sources loaded`
- `Curated outputs`
- `Pending`

Why this matters:
- it gives future AI sessions fast situational awareness
- it reduces the need to inspect the whole tree to understand project state

This does not need complex automation initially. Even consistent update conventions would help.

---

## Medium-Value Features

These are useful, but not as urgent as the items above.

### 7. Project Focus Settings

Add optional project-level settings such as:
- `projectFocus`
- `sourceTypes`
- `outputStyle`

Why:
- `Run AI` can pass better startup context
- the project becomes easier for future sessions to interpret quickly

Keep this optional and lightweight.

---

### 8. Summary / Report Templates

Add starter templates such as:
- `output/summary-template.md`
- `output/report-template.md`

Why:
- helps normalize outputs
- reduces ad hoc report structure
- makes later Q/A and reporting sessions more consistent

---

### 9. Coverage Tracking

Add simple processing coverage tracking for sources.

Examples:
- which sources are only ingested
- which have extraction completed
- which have been curated
- which need review

This could be powered by the source manifest rather than a separate system.

Why:
- useful for multi-document projects
- helps avoid skipped or duplicated work

---

## Things Not To Rush

These ideas may become useful later, but should not define Phase 2.

Avoid rushing into:
- OCR pipelines
- PDF parsing automation built directly into Switchboard
- vector search / RAG features
- databases
- background ingestion daemons
- complex document ETL systems

Reason:
- these add large technical scope quickly
- they are unnecessary before the basic project workflow is proven in real use
- the module should first validate project structure and repeatable human/AI workflow

---

## Menu Additions For Phase 2

Potential project menu additions:
- `Register Source`
- `Open Inbox`
- `Open Raw Data`
- `Open Extracted Data`
- `Open Curated Data`
- `Create Extraction Batch`
- `Curate Extracted Data`

Not all of these need to ship at once, but this is the right direction.

---

## Suggested Implementation Order

1. Add `data/sources.json` support and a simple source manifest helper.
2. Implement `Register Source`.
3. Add menu shortcuts for `Open Raw Data`, `Open Extracted Data`, and `Open Curated Data`.
4. Implement `Create Extraction Batch`.
5. Implement `Curate Extracted Data`.
6. Improve `context.md` update conventions around sources and curated outputs.
7. Optionally add project-level metadata such as `projectFocus` and `outputStyle`.
8. Add summary/report templates if real projects show they are needed.

---

## Validation Scenarios

Phase 2 should be validated with a real project like this:

1. Create a General Work project.
2. Add 5 long PDFs to `inbox/`.
3. Register them into `data/raw/`.
4. Confirm `data/sources.json` reflects all five sources.
5. Create an extraction batch for the source set.
6. Run orchestrator mode against the batch.
7. Save intermediate outputs in `data/extracted/`.
8. Curate the best results into `data/curated/`.
9. Switch to basic mode later and use AI to answer questions from the curated corpus.

If that works cleanly, the module is doing the right job.

---

## Summary

Phase 2 should make the `general` module genuinely useful for document-heavy and knowledge-organization work.

The most valuable additions are:
- `Register Source`
- a source manifest
- direct menu access to raw/extracted/curated folders
- `Create Extraction Batch`
- `Curate Extracted Data`

Those features directly support the intended model:
- orchestrator mode builds an accurate, organized corpus
- basic mode uses that corpus later
