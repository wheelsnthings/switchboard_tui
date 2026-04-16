# Web App Blueprint

This folder is the starter blueprint for new webapp projects created from the TUI platform.

When a new webapp project is created, this folder is copied into the project directory and the placeholders in `context.md` are filled in with the project name and creation date.

## What gets copied

- `AGENTS.md` — agent rules, declares the active mode (basic by default)
- `context.md` — append-only project log with State and Log sections
- `conversation-context.md` — drop zone for pasting prior planning context
- `project-tools.md` — project-local workflow definitions
- `scripts/init-project.ps1` — initializes git and creates the first commit
- `scripts/sort-inbox.ps1` — routes inbox files to the correct project folder
- `inbox/` — staging area for newly added files
- `src/`, `assets/`, `tests/`, `output/` — standard project folders
- `docs/notes/`, `docs/plans/`, `docs/references/` — documentation folders

## Modes

Projects start in basic mode. The active mode is declared in `AGENTS.md` and stored in the project settings.

The orchestrator mode can be added later from the project menu in Switchboard. When active, orchestrator files live in an `orchestrator/` subfolder and `AGENTS.md` is rewritten to declare the new mode. Switching back to basic mode restores the basic `AGENTS.md` — the orchestrator subfolder stays but the AI ignores it.
