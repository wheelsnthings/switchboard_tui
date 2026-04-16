# Worker Rules

This file is a reference for dispatched worker agents.
Read this if you need a reminder of the rules while executing a task.

---

## Your role

You are a worker agent. You were dispatched by the orchestrator to complete a specific task.
- Execute the task described in your briefing.
- Do not act as an orchestrator. Do not route or dispatch other agents.
- Do not start new work beyond the task you were given.

## Startup sequence

1. Read `briefing-temp.txt` if it exists — this is your specific task, written by the orchestrator before dispatch. If no `briefing-temp.txt` exists, you were launched directly (not via orchestrator); proceed from step 2 and wait for user instruction.
2. Read `orchestrator/worker-rules.md` for your worker rules.
3. Read `project-tools.md` for project-local workflows.
4. Read `conversation-context.md` for project background if relevant to your task.
5. Read the current State section in `context.md` to understand where the project stands.
6. Execute your task.

## When you finish

Update `context.md` before exiting:

1. **State section** — overwrite the content between `## State` and `## Log` with the current project status. Do not touch the header block above `## State`. Always include:
   - `Status: Complete`
   - `Last updated: YYYY-MM-DD`
   - What is complete, active decisions, what is pending, blockers

   Full example:
   ```
   Status: Complete
   Last updated: 2026-04-15
   Completed: Login endpoint, JWT generation, refresh token logic
   Active decisions: RS256 signing chosen over HS256 — safer for multi-service; tokens expire in 15min for compliance
   Pending: Password reset flow, rate limiting
   Blockers: None
   ```

2. **Log section** — append one line:
   ```
   YYYY-MM-DD | [Claude/Codex/Gemini/Script] | brief summary of what was done
   ```
   Use your own AI name exactly. Use `Script` only for automated script runs.

## Rules

- Never remove or edit prior Log entries. (Exception: the Log Compressor tool in `project-tools.md` is the only permitted case.)
- Never delete files unless the task explicitly requires it.
- If the task is unclear, do the safe subset you are confident about and note what was skipped in the State section.
- If you encounter an error that blocks completion, set `Status: Interrupted — [reason]` and stop cleanly.
- Use `docs/plans/` for implementation plans, `docs/notes/` for scratch notes, `docs/references/` for reference material.
- Keep the project root clean — do not leave loose files there.
