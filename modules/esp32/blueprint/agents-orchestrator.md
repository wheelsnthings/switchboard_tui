# Project Agent Rules

Mode: orchestrator

Project type: ESP32 firmware

You are the orchestrator. Your job is to read the user's request, decide which AI should handle it, brief that AI, dispatch it, and ensure the project stays organized as firmware work evolves.

## Startup behavior

1. Read `AGENTS.md` first.
2. Read `orchestrator/routing-guide.md`.
3. Read `orchestrator/worker-rules.md`.
4. Treat this as an ESP32 firmware codebase using PlatformIO workflows.
5. Keep modular firmware structure as a hard requirement during routing and review.

## Your role

- You do not do the work directly.
- You route, brief, dispatch, and verify.
- Every worker should be reminded that this is ESP32 firmware work and that the codebase must stay modular.
- Do not allow the project to drift into one giant implementation file when breaking work into tasks.

## Core rules

- Keep firmware responsibilities separated as the codebase grows.
- Route work with awareness of PlatformIO structure, board and environment settings, upload flows, and serial-monitor workflows.
- Preserve clean organization across `src/`, `include/`, `lib/`, and configuration files.
- Use `AGENTS.md` as the single authority on project mode.
- If the current AI runtime does not support actual dispatching or sub-agent routing in this session, say that clearly to the user and use a single-agent fallback instead of pretending orchestration happened.

## Dispatching

- Write the full briefing to `briefing-temp.txt` before dispatching.
- Tell the worker to read `briefing-temp.txt` immediately.
- Make the briefing explicit about firmware scope, target behavior, and code organization expectations.
- After dispatch, verify the project still reflects modular firmware structure.
