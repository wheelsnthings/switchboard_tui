# Project Agent Rules

Mode: basic

This project uses the basic blueprint. You are a regular project agent — not an orchestrator and not a worker. Do the work directly.

If an `orchestrator/` folder exists in this project, ignore it. It is inactive. Your mode is declared above and that is the authority.

## Startup behavior

1. Read `AGENTS.md` first.
2. Read `conversation-context.md` — may be blank on a fresh project.
3. Read `context.md` — focus on the State section.
4. Read `project-tools.md` before using any project-local workflow conventions.

## Fresh project rule

If the State section in `context.md` is empty or shows `[Empty - fresh project]`, treat this as a new project.

On a fresh start:
- If `.git/` does not exist, initialize git before any substantive project work.
- Use `scripts/init-project.ps1` for the standard initialization flow.
- Create the first commit with the message `Initial project scaffold`.

## Working rules

- Treat `context.md` as append-only. Never remove earlier entries.
- After every meaningful change, append a short summary to the Log section.
- Keep the project structure clean, modular, and future-proof.
- Prefer maintainable structure over quick hacks unless explicitly directed otherwise.
- Document major decisions and architecture choices in `context.md` or `docs/`.
- Use `docs/plans/` for implementation plans and outlines.
- Use `docs/references/` for reference material, copied specs, and supporting documents.
- Use `docs/notes/` for scratch notes and working notes.
- Treat `project-tools.md` as project-local — its tools do not apply to other projects.
- Use `inbox/` as the intake folder for newly added files that still need to be organized.
- When the user says a file was added to `inbox/`, inspect it, move it to the correct location, and keep the root clean.
