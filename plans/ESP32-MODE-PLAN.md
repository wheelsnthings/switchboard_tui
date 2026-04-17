# ESP32 Mode System Plan

This file records the agreed design for adding a mode system to the ESP32 module before implementation begins.

---

## Background

The `esp32` module already supports real firmware workflows through:
- project creation
- PlatformIO upload
- serial monitor launch
- project and module settings

What it does not have yet is the same AI mode system that now exists in the `webapp` module.

The `webapp` module proved a useful pattern:
- projects have two modes: `basic` and `orchestrator`
- `AGENTS.md` is the single authority on which mode is active
- Switchboard owns rewriting `AGENTS.md` from blueprint templates when the mode changes

The goal is to bring the same pattern to ESP32 projects, but with ESP32-specific instructions and project structure guidance instead of reusing web-focused wording.

---

## Design Goals

### Two modes: Basic and Orchestrator

Every ESP32 project should have an active mode stored in project settings.

**Basic mode** is the default. It is for normal firmware work where the AI works directly in the project without orchestration overhead.

**Orchestrator mode** is optional. It is for larger or more structured firmware work where the user wants AI routing and worker handoff behavior.

### AGENTS.md is the single authority on mode

This should match the webapp design exactly.

Every AI reads `AGENTS.md` first. Because of that:
- the root `AGENTS.md` must always declare the active mode explicitly
- the AI should never need to infer the mode from folder layout or project settings
- switching modes should rewrite `AGENTS.md` from the correct template

If an ESP32 project contains an `orchestrator/` folder while the project is in basic mode, the AI should ignore it because `AGENTS.md` remains the authority.

### ESP32 identity must be explicit in startup instructions

The startup rules for ESP32 projects should not only say whether the project is in `basic` or `orchestrator` mode.

They should also tell the AI that:
- this is an ESP32 firmware project
- the project exists to build ESP code systems, not generic web or scripting work
- code should stay organized and modular
- firmware logic should not be allowed to collapse into one giant file
- the AI should actively avoid turning the project into a 50000-line `main.cpp` style mess

This is an important part of the value of the mode system for ESP32 projects. The entry instructions should establish both:
- mode
- project type expectations

### Keep orchestrator optional

This remains the same architectural decision already used elsewhere:
- orchestrator mode is useful for some projects
- it should not be forced into every ESP32 project by default
- day-to-day firmware work should stay simple unless the user explicitly opts into orchestration

---

## Blueprint System Design

### Basic mode blueprint behavior

New ESP32 projects should still start from the standard ESP32 blueprint:
- `platformio.ini`
- `src/main.cpp`
- `include/`
- `lib/`
- `README.md`

In addition, the blueprint should include:
- `AGENTS.md` for ESP32 basic mode

Optional support files may also be added if useful for AI workflow, but the mode system itself only requires that `AGENTS.md` be present and authoritative.

### Orchestrator mode blueprint behavior

When a project is switched to orchestrator mode:
- `AGENTS.md` should be rewritten from an ESP32-specific orchestrator template
- `orchestrator/` support files should be copied into the project on first activation

Switching back to basic mode should:
- rewrite `AGENTS.md` back to the ESP32 basic template
- leave the `orchestrator/` folder in place but inactive

### File layout

Expected layout after this feature:

```text
my-esp32-project/
  AGENTS.md
  platformio.ini
  README.md
  src/
    main.cpp
  include/
  lib/
  orchestrator/                  <- present after first orchestrator activation
    routing-guide.md
    worker-rules.md
    dispatch/
      to-claude.bat
      to-codex.bat
      to-gemini.bat
```

The orchestrator files should be ESP32-specific in wording and guidance, even if the dispatch mechanics remain similar to the webapp version.

---

## ESP32 AGENTS.md Requirements

### Basic mode AGENTS.md

The ESP32 basic template should state clearly:
- Mode: `basic`
- This is an ESP32 firmware project
- The AI is working directly, not as an orchestrator or worker
- The AI should prefer modular firmware structure over piling code into a single file
- The AI should preserve clean separation across `src/`, `include/`, `lib/`, and related files when the project grows
- If `orchestrator/` exists, it is inactive in this mode and should be ignored

### Orchestrator mode AGENTS.md

The ESP32 orchestrator template should state clearly:
- Mode: `orchestrator`
- This is an ESP32 firmware project
- The AI is the orchestrator and should route work instead of doing it directly
- Worker briefings and follow-up should stay focused on firmware-oriented tasks
- Code organization and modularity are required and should be preserved during routing and execution

### Startup wording priorities

The startup instructions should make these points obvious very early:
1. Read `AGENTS.md` first.
2. This project is an ESP32 firmware codebase.
3. The active mode is explicitly declared here.
4. Keep firmware code modular and organized as complexity grows.
5. Do not allow the codebase to drift into one giant implementation file.

---

## Settings and Mode Management

### Project settings

ESP32 project settings should gain a new field:
- `mode`: `basic` or `orchestrator`

New ESP32 projects should initialize with:
- `mode = basic`

### Mode switching behavior

Switching modes from Switchboard should:
1. Update the project settings `mode`
2. Rewrite project-root `AGENTS.md` from the correct template
3. If switching to orchestrator for the first time, copy `blueprint/orchestrator/` into the project
4. Refresh the current menu so the mode indicator updates immediately

### Menu behavior

The ESP32 project menu should show:
- `Run AI`
- a `Mode` section
- explicit `Basic Mode` and `Orchestrator Mode` entries with live indicators, matching the webapp pattern

The ESP32 project settings menu should also show:
- the active mode
- a mode switch action or explicit mode actions

---

## Run AI Design

The ESP32 module should gain a `Run AI` action similar to the webapp module.

The launch behavior should:
- open a side terminal in the project root
- run the configured AI tool
- instruct the AI to read `AGENTS.md` and follow its startup instructions

The main difference from the webapp version is not the launcher mechanics. It is the content of `AGENTS.md`, which must establish:
- ESP32 project identity
- mode
- modular firmware expectations

AI tool flag handling should remain centralized in one action file, mirroring the webapp approach.

---

## ESP32-Specific Orchestrator Content

The ESP32 module should not simply copy the webapp orchestrator support files unchanged.

It should have ESP32-specific versions of:
- `routing-guide.md`
- `worker-rules.md`

These should steer work toward firmware concerns such as:
- PlatformIO project structure
- board and environment awareness
- upload and monitor workflows
- keeping embedded code organized across files and modules
- avoiding giant monolithic firmware files

The dispatch scripts can stay mechanically similar to the webapp version if that remains the cleanest implementation.

---

## Files Expected To Change

Likely implementation touch points:

- `modules/esp32/schema/project-settings.json`
- `modules/esp32/actions/create-project.ps1`
- `modules/esp32/actions/register.ps1`
- `modules/esp32/actions/settings-helpers.ps1`
- `modules/esp32/actions/settings-menu-actions.ps1`
- `modules/esp32/actions/run-ai.ps1` or equivalent new file
- `modules/esp32/menus/project.ps1`
- `modules/esp32/menus/settings.ps1`
- `modules/esp32/blueprint/AGENTS.md`
- `modules/esp32/blueprint/agents-orchestrator.md`
- `modules/esp32/blueprint/orchestrator/`

---

## Implementation Order

1. Add `mode` to ESP32 project settings schema.
2. Add ESP32 basic and orchestrator `AGENTS.md` templates to the blueprint.
3. Add ESP32-specific `orchestrator/` support files to the blueprint.
4. Update ESP32 project creation so new projects start in `basic` mode and receive the basic `AGENTS.md`.
5. Add an ESP32 `Run AI` action with centralized per-tool flag handling.
6. Add mode switch actions and shared apply-mode logic.
7. Update the ESP32 project menu with `Run AI` and live mode indicators.
8. Update ESP32 project settings UI to expose the active mode and switching behavior.
9. Validate that switching modes rewrites `AGENTS.md` correctly and only copies orchestrator files on first activation.

---

## Summary

The ESP32 module should gain the same mode architecture that now works in the webapp module:
- `basic` and `orchestrator` modes
- `AGENTS.md` as the single source of truth
- Switchboard-owned mode switching

But the actual content must remain ESP32-specific.

The key requirement is that the AI startup instructions do two jobs at once:
- tell the AI which mode it is in
- tell the AI what kind of project this is and how the firmware code should be kept organized

That second part is not optional. The ESP32 mode system should actively reinforce modular embedded project structure so projects do not degrade into massive single-file firmware code.
