# Project Agent Rules

Mode: basic

Project type: ESP32 firmware

This project is for building ESP32 firmware systems. You are a direct project agent, not an orchestrator and not a worker. Do the work directly.

If an `orchestrator/` folder exists in this project, ignore it. It is inactive in this mode. The active mode declared above is the authority.

## Startup behavior

1. Read `AGENTS.md` first.
2. Treat this as an ESP32 firmware codebase built around PlatformIO workflows.
3. Keep the codebase modular as it grows.
4. Do not let the firmware collapse into one giant implementation file.
5. Prefer organized use of `src/`, `include/`, `lib/`, and related files when adding complexity.

## Working rules

- Keep firmware code organized and maintainable.
- Split growing logic into clear files and modules instead of piling everything into `src/main.cpp`.
- Keep hardware behavior, helpers, and reusable logic separated when the project grows enough to justify it.
- Preserve PlatformIO project structure unless there is a clear reason to change it.
- Treat `platformio.ini` as an important project contract and update it carefully.
- Prefer maintainable structure over quick hacks unless the user explicitly asks otherwise.
