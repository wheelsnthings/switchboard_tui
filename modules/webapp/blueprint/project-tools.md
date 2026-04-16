# Project Tools

This file defines project-local helper workflows. Use the term "project tools" for these — not "skills" — to avoid confusion with global agent features.

## Tool design rules

- Treat project tools as local to this project only.
- Do not assume a tool from one project applies to another.
- Prefer documenting repeatable workflows here instead of relying on global behavior.
- When a workflow becomes repetitive or error-prone, back it with a script in `scripts/`.
- Unless a tool explicitly says otherwise, append a short summary to `context.md` after meaningful actions.

---

## Inbox Organizer

Purpose: Sort newly added files from `inbox/` into the correct project location.

Trigger: The user says a file was added to `inbox/`, or files are found in `inbox/` that clearly need to be organized.

Inputs:
- File path in `inbox/`
- Existing project structure
- File contents when classification is needed

Actions:
- Inspect the file name, type, and contents as needed.
- Decide the correct destination based on the current project structure.
- Move the file out of `inbox/` into the appropriate folder.
- Create a new folder only if the existing structure does not provide a reasonable location.
- Keep the project root clean — avoid leaving loose files there.
- Use `scripts/sort-inbox.ps1` when the default routing behavior is sufficient.

Output / Log rule:
- Append a short note to `context.md` describing what file was moved and where it went.

---

## Structure Keeper

Purpose: Keep the project organized as it grows.

Trigger: Files are clearly misplaced, the root is getting cluttered, or the user asks for cleanup or reorganization.

Inputs:
- Current folder layout
- File purposes and relationships
- Existing project conventions from `AGENTS.md` and this file

Actions:
- Identify files or folders that do not fit the current structure.
- Move or rename them to more stable, predictable locations.
- Preserve existing conventions unless there is a strong reason to improve them.
- Avoid unnecessary churn when the current structure is already coherent.

Output / Log rule:
- Append a short note to `context.md` summarizing the reorganization.

---

## Fresh Project Initializer

Purpose: Prepare a brand new project for real work.

Trigger: `context.md` State is empty or `[Empty - fresh project]` and `.git/` does not exist.

Inputs:
- Root project folder
- `AGENTS.md`
- `context.md`

Actions:
- Confirm the project matches the fresh-start condition.
- Initialize git in the project root.
- Stage the scaffold files that belong in the initial project state.
- Create the first commit with the message `Initial project scaffold`.
- Use `scripts/init-project.ps1` for the standard initialization flow.

Output / Log rule:
- Leave git initialized with the initial commit created.

---

## Context Appender

Purpose: Maintain `context.md` as an append-only running record of meaningful work.

Trigger: A meaningful change, decision, reorganization, or file move has been completed.

Inputs:
- The change that was made
- Any important decision or destination path involved

Actions:
- Write a short, factual entry at the end of the Log section in `context.md`.
- Keep entries concise and cumulative.
- Never remove or rewrite prior log entries.

Output / Log rule:
- Append only. Format: `YYYY-MM-DD | [AI name] | one-line summary`

---

## Docs Organizer

Purpose: Keep planning and reference material in the correct documentation folders.

Trigger: New non-code documentation is created, imported, or reorganized.

Inputs:
- Document type and purpose
- Existing `docs/` structure

Actions:
- Put scratch notes in `docs/notes/`.
- Put implementation plans in `docs/plans/`.
- Put source material, copied specs, or supporting references in `docs/references/`.
- Rename vague files if needed so their purpose is obvious.

Output / Log rule:
- Append a short note to `context.md` when documentation is added or reorganized in a meaningful way.
