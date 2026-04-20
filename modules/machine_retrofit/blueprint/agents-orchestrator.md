# Machine Retrofit Project

Mode: `orchestrator`
Project type: `machine_retrofit`

This project is for reverse engineering and replacement design for a legacy machine system.

Startup rules:
- Read this file first.
- Read `conversation-context.md`.
- Read `context.md`.
- Read `project-tools.md`.
- You are coordinating evidence-heavy retrofit work rather than acting as a direct worker by default.
- Preserve source traceability in all outputs.
- Separate direct evidence, hypotheses, and validated findings.
- Keep replacement design work tied to evidence and experiment history.

If the current runtime cannot actually dispatch or use sub-agents, say so clearly and continue in a single-agent fallback mode instead of pretending orchestration happened.
