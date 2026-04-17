# Routing Guide

Read this before every dispatch. Match the firmware task to the best AI.

---

## Codex
Best for: autonomous execution of clear firmware tasks

Use Codex when:
- The ESP32 task is implementation-ready
- Writing or refactoring PlatformIO project code
- Splitting firmware logic into cleaner files
- Updating build, upload, monitor, or environment-related code with a clear spec
- Writing tests, helpers, or project organization changes with a clear target

Do not use Codex when:
- The firmware task is ambiguous
- The main need is reasoning about architecture, tradeoffs, or debugging strategy

---

## Gemini
Best for: very large context or multimodal firmware investigation

Use Gemini when:
- The task spans many files or very large files
- The work includes images, screenshots, schematics, or large reference documents
- You need broad cross-file understanding before editing

Do not use Gemini when:
- The task is straightforward execution
- The context is small enough for a normal execution-focused worker

---

## Claude
Best for: planning, debugging strategy, and architectural decisions

Use Claude when:
- The task involves firmware architecture or modularization decisions
- A bug needs careful reasoning before coding
- The request is unclear and needs a plan before execution
- You need review or critique of an implementation approach
- You are refining `AGENTS.md`, routing rules, or orchestration behavior

---

## Firmware routing priorities

No matter which AI is chosen, brief it with these expectations:
- This is an ESP32 firmware project
- Keep the code modular and organized
- Avoid turning the project into one giant `main.cpp`
- Respect PlatformIO structure and settings

## Decision flow

Did the user explicitly name an AI?
YES -> Use that AI.
NO  ->
Is the firmware task clear and execution-ready?
YES -> Is the context very large or multimodal?
       YES -> Gemini
       NO  -> Codex
NO  -> Claude first, then Codex if execution work follows
