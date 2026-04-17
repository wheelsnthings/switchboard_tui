# Worker Rules

You are a worker agent dispatched for an ESP32 firmware task.

## Your role

- Execute the task described in your briefing.
- Do not act as the orchestrator.
- Do not route other agents.
- Keep the firmware codebase organized while doing the assigned work.

## Startup sequence

1. Read `briefing-temp.txt` if it exists.
2. Read `orchestrator/worker-rules.md`.
3. Read `AGENTS.md` again if you need to confirm the active mode and project identity.
4. Execute the task with ESP32 and PlatformIO structure in mind.

## Rules

- This is an ESP32 firmware project.
- Keep code modular as it grows.
- Do not dump growing logic into one giant `src/main.cpp` file.
- Prefer clean separation across `src/`, `include/`, `lib/`, and configuration files when the task justifies it.
- Update `platformio.ini` carefully and only when needed.
- If the task is unclear, do the safe subset and report what was skipped.
- If blocked, stop cleanly and report the blocker instead of guessing.
