# Switchboard AI Handoff

This file is the first-stop handoff for any new AI working on this project.

Read this file first, then read the referenced project docs and code files.

## What This Project Is

`Switchboard` is a Windows-first PowerShell TUI platform that acts as a central control surface for different project types.

It is not a single-purpose app.

It is meant to be a reusable host system that can:
- create and manage projects from specialized blueprints
- provide a structured TUI for browsing, settings, project actions, and tooling
- support different project types through modules
- stay organized as it grows instead of collapsing into one giant PowerShell script

Current active module focus:
- `esp32`
- `webapp` (now fully implemented)

Other modules exist as scaffolding:
- `python`

## Core Design Intent

The project is intentionally split into:
- host platform core
- reusable menus/actions/browser/runtime helpers
- specialist modules
- per-module blueprints
- per-project data/settings/metadata

The system should stay modular.

The core should not absorb project-type-specific workflow logic unless it is truly platform-wide.

ESP32-specific behavior should live in the ESP32 module, not in random shared core files.

## High-Level Goal

The immediate practical goal has been:
- make the host platform solid
- make the ESP32 module work end to end with real PlatformIO workflows
- avoid hacks that would make future modules harder to build

The broader long-term goal is:
- one TUI platform
- multiple specialist blueprints/modules
- clean enough architecture that it can keep growing over time

## Workspace And Root Context

Current workspace root:
- `C:\Users\Owner\Desktop\switchboardv2`

Active project folder:
- `switchboard/`

Reference/archive material exists outside the active project:
- `reference/`

The project used to live in a different workspace/folder name before being renamed/moved.

That matters because portability is a real requirement.

Historical note:
- some absolute paths in this handoff are from an older workspace location and should be treated as reference only
- use the current repo root and shared filesystem helpers instead of assuming those older paths are still valid

## Portability Requirement

This project will move:
- to different folders on the same machine
- to a different computer at home
- possibly back and forth

Because of that, the system should not depend on fragile absolute paths when a relative/project-root-based path will work.

Important portability expectations:
- managed projects inside the Switchboard tree should move with the workspace cleanly
- imported projects inside the Switchboard tree should be stored relative to the Switchboard root when possible
- imported external projects can remain absolute, but missing paths must fail soft and not break startup
- stale persisted state should be cleaned or ignored if the stored path no longer exists
- module/project settings should be rooted through platform helpers, not hardcoded desktop paths
- any new feature should be reviewed with “what happens if this folder moves?” in mind

This is not optional. A new AI should preserve this rule in future changes.

## What To Read First

A new AI should read these files first, in roughly this order:

1. [SYSTEM-OVERVIEW.md](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/SYSTEM-OVERVIEW.md)
2. [PRE-ESP32-PLAN.md](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/PRE-ESP32-PLAN.md)
3. [README.md](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/README.md)
4. [app/bootstrap.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/app/bootstrap.ps1)
5. [app/core/app.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/app/core/app.ps1)
6. [app/core/renderer.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/app/core/renderer.ps1)
7. [app/core/modules.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/app/core/modules.ps1)
8. [app/core/filesystem.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/app/core/filesystem.ps1)
9. [app/core/terminal.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/app/core/terminal.ps1)
10. [app/core/window.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/app/core/window.ps1)

Then read the ESP32 module:

11. [modules/esp32/module.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/module.ps1)
12. [modules/esp32/menus/root.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/menus/root.ps1)
13. [modules/esp32/menus/project.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/menus/project.ps1)
14. [modules/esp32/menus/settings.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/menus/settings.ps1)
15. [modules/esp32/menus/selectors.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/menus/selectors.ps1)
16. [modules/esp32/actions/register.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/actions/register.ps1)
17. [modules/esp32/actions/settings-helpers.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/actions/settings-helpers.ps1)
18. [modules/esp32/actions/settings-menu-actions.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/actions/settings-menu-actions.ps1)
19. [modules/esp32/actions/upload.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/actions/upload.ps1)
20. [modules/esp32/actions/serial-monitor.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/actions/serial-monitor.ps1)
21. [modules/esp32/actions/import-project.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/actions/import-project.ps1)
22. [modules/esp32/blueprint/platformio.ini](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/blueprint/platformio.ini)
23. [modules/esp32/blueprint/src/main.cpp](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/blueprint/src/main.cpp)

Then read the webapp module:

24. [modules/webapp/module.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/module.ps1)
25. [modules/webapp/menus/project.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/menus/project.ps1)
26. [modules/webapp/menus/settings.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/menus/settings.ps1)
27. [modules/webapp/actions/register.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/actions/register.ps1)
28. [modules/webapp/actions/settings-helpers.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/actions/settings-helpers.ps1)
29. [modules/webapp/actions/settings-menu-actions.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/actions/settings-menu-actions.ps1)
30. [modules/webapp/actions/dev.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/actions/dev.ps1)
31. [modules/webapp/actions/run-ai.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/actions/run-ai.ps1)
32. [modules/webapp/actions/create-project.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/actions/create-project.ps1)
33. [modules/webapp/blueprint/AGENTS.md](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/blueprint/AGENTS.md)
34. [modules/webapp/blueprint/agents-orchestrator.md](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/blueprint/agents-orchestrator.md)
35. [WEBAPP-PLAN.md](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/WEBAPP-PLAN.md)

## Current Project State

The platform is no longer in early scaffold shape.

The host platform is already fairly mature:
- startup/bootstrap works
- menu stack works
- action registry works
- module manifests/actions load
- sectioned menus work
- project creation works
- directory browser works
- copy/paste/delete browser flows work
- multi-monitor placement exists
- side-launch terminal chooser exists
- custom header/logo system exists
- live header values now exist
- directory browser now auto-detects user folders (Desktop, Downloads, Documents, etc.) using [Environment]::GetFolderPath() — portable across machines

The current practical result:
- ESP32 can be created from the TUI
- ESP32 settings can be managed from in-app menus
- PlatformIO can be resolved automatically or via explicit setting
- upload works against real hardware
- serial monitor launches successfully
- webapp module is now fully implemented (see webapp section below)

This is no longer theoretical. Real upload was verified.

## Current ESP32 Validation Status

The current judgment is:
- initial live validation passed
- long-term real-world validation is still ongoing

In plain terms:
- the ESP32 module appears to work in testing
- the user still wants to validate it over time on real projects before declaring it “done forever”

That is the correct stance.

Do not assume that because one upload worked, nothing else can go wrong.

But also do not regress the architecture by reopening solved platform questions unnecessarily.

## Important Architectural Decisions Already Made

### 1. The ESP32 blueprint should NOT default to the orchestrator system

This was discussed explicitly.

Decision:
- the orchestrator blueprint is not the default ESP32 blueprint
- day-to-day ESP32 work should be plain PlatformIO-oriented work
- if multi-AI review/orchestration is wanted later, it should be optional and manually invoked

Reason:
- normal ESP32 workflow does not need an orchestrator sitting inside every firmware project
- it adds complexity where it is not needed

### 2. Switchboard should support import/adoption of existing PlatformIO projects

This is already implemented.

Existing PlatformIO projects can be adopted instead of copied into `projects/esp32/`.

### 3. Portability matters

This has already driven multiple changes:
- stale state cleanup
- project-index portability improvements
- relative storage for internal imported project paths when possible
- avoiding path assumptions tied to the Desktop

Any future AI should continue protecting this.

### 4. The TUI should stay modular

Avoid:
- giant all-in-one menu scripts
- random module logic in core
- one-off hacks that bypass the platform architecture

Prefer:
- module-owned actions
- module-owned menus
- shared core helpers only when the concern is truly shared

### 5. The webapp module uses AGENTS.md as the single authority on project mode

This was a deliberate design choice.

The webapp module supports two project modes:
- `basic` — plain blueprint, AGENTS.md declares normal workflow
- `orchestrator` — multi-AI orchestration enabled, AGENTS.md routes to specific agents

The problem this solves:
- if both basic and orchestrator instructions coexist in the project, the AI cannot tell which set to follow
- making AGENTS.md the single authority means there is never ambiguity

How it works:
- when a project is created, `blueprint/AGENTS.md` is copied to the project root
- Switchboard owns writing AGENTS.md — the AI should treat it as read-only
- when switching to orchestrator mode, Switchboard rewrites AGENTS.md from `blueprint/agents-orchestrator.md`
- when switching back to basic, it rewrites from `blueprint/AGENTS.md`
- the orchestrator files live in `orchestrator/` subfolder and are inert when AGENTS.md does not reference them

A new AI should not modify AGENTS.md inside webapp projects manually.

That file is owned by Switchboard mode-switching.

### 6. The webapp module blueprint uses placeholder substitution

Blueprint files are copied on project creation.

Files may contain these placeholders that are substituted by `create-project.ps1`:
- `{{PROJECT_NAME}}` — the name entered by the user
- `{{CREATED_DATE}}` — ISO date at creation time

Currently substituted in `context.md`.

If new blueprint files with placeholders are added, `create-project.ps1` must be updated to substitute them.

### 7. The webapp Run AI action uses per-tool flags

Different AI CLI tools require different flags for non-interactive/auto mode:
- `codex` uses `--full-auto`
- `claude` uses `--permission-mode dontAsk`
- `gemini` uses `--yolo`

The Run AI action reads `aiTool` from module settings and passes the correct flag.

If a new tool is added, update the switch statement in `modules/webapp/actions/run-ai.ps1`.

## Current UI / TUI Behavior

The TUI currently supports:
- arrow-key navigation
- blinking block cursor
- centered ASCII logo header
- green-on-black theme
- monitor-aware placement
- side selection for launching terminals
- file browser with copy/create/paste/delete behavior
- project/module menus

Header behavior now includes:
- `STATUS:` active vs deselected depending on focus
- `TIME:` live clock
- `CLIP:` empty/file/dir depending on internal clipboard state

The header should update without shifting the ASCII border.

That fixed-width behavior was intentional and should be preserved.

## Current Notification / Message Behavior

This area was just changed.

Normal `Show-Message` calls inside the TUI no longer default to blocking modal screens.

Current intended behavior:
- normal in-app messages use a notification row in the menu footer area
- sticky notifications remain until next keypress
- some success notices can be timed

Recent specific behavior added:
- ESP32 upload success notice
- ESP32 serial monitor success notice

These are intended to show for about 3000ms.

If a future AI touches the notification system, it should understand:
- blocking modal messages were causing the clock/status to freeze
- the user does not want normal success/info messages to pause the system

## Known Important Files And Responsibilities

### Core runtime

- [app/core/app.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/app/core/app.ps1)
  Main loop, redraw control, idle updates, key handling.

- [app/core/renderer.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/app/core/renderer.ps1)
  Header rendering, menu rendering, notifications, prompts, message behavior.

- [app/core/state.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/app/core/state.ps1)
  App state, persisted state, blink settings, header values, notification state.

- [app/core/window.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/app/core/window.ps1)
  Screen selection, focus detection, title handling, placement helpers.

- [app/core/terminal.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/app/core/terminal.ps1)
  Side-launched terminal behavior.
  Important recent change: `wt.exe` path no longer blocks the TUI waiting on foreground window detection.

- [app/core/filesystem.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/app/core/filesystem.ps1)
  Platform paths, project index handling, JSON/text IO, normalization, portability helpers.

- [app/core/modules.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/app/core/modules.ps1)
  Module manifest import, module validation, module project discovery.

### ESP32 module

- [modules/esp32/module.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/module.ps1)
  Module contract, root/project menu factories, action ownership.

- [modules/esp32/actions/settings-helpers.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/actions/settings-helpers.ps1)
  ESP32 settings load/save/effective resolution, PlatformIO detection, environment parsing, port detection.

- [modules/esp32/actions/settings-menu-actions.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/actions/settings-menu-actions.ps1)
  Guided in-app settings changes.

- [modules/esp32/actions/upload.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/actions/upload.ps1)
  Real PlatformIO upload launch behavior.

- [modules/esp32/actions/serial-monitor.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/actions/serial-monitor.ps1)
  Real PlatformIO monitor launch behavior.

- [modules/esp32/actions/import-project.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/actions/import-project.ps1)
  Existing project adoption path.

- [modules/esp32/menus/settings.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/menus/settings.ps1)
  ESP32 settings menu.

- [modules/esp32/menus/selectors.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/esp32/menus/selectors.ps1)
  Board/port selectors.

### Webapp module

- [modules/webapp/module.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/module.ps1)
  Module contract, ProjectMenuFactory (dynamic — reads mode for block indicators).

- [modules/webapp/actions/settings-helpers.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/actions/settings-helpers.ps1)
  Module and project settings load/save, effective settings resolution, string setting prompt helper.

- [modules/webapp/actions/settings-menu-actions.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/actions/settings-menu-actions.ps1)
  Settings menu navigation helpers, all settings change actions, `Invoke-WebAppApplyMode` (shared mode switch logic).

- [modules/webapp/actions/dev.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/actions/dev.ps1)
  Launches dev workflow command in a side terminal.

- [modules/webapp/actions/test.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/actions/test.ps1)
  Launches test command in a side terminal.

- [modules/webapp/actions/run-ai.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/actions/run-ai.ps1)
  Launches configured AI tool with correct flags, cd to project, instructs AI to read AGENTS.md.

- [modules/webapp/actions/create-project.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/actions/create-project.ps1)
  Blueprint copy, placeholder substitution, initial project settings write.

- [modules/webapp/menus/project.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/menus/project.ps1)
  Dynamic project menu with block-character mode indicators.

- [modules/webapp/menus/settings.ps1](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/menus/settings.ps1)
  Module and project settings menus.

- [modules/webapp/blueprint/AGENTS.md](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/blueprint/AGENTS.md)
  Basic mode AGENTS.md template. Copied to project root on creation.

- [modules/webapp/blueprint/agents-orchestrator.md](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/blueprint/agents-orchestrator.md)
  Orchestrator mode AGENTS.md template. Written to project root when switching to orchestrator mode.

- [modules/webapp/blueprint/context.md](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/blueprint/context.md)
  Project context/log template with `{{PROJECT_NAME}}` and `{{CREATED_DATE}}` placeholders.

- [modules/webapp/blueprint/orchestrator/](/abs/path/C:/Users/Owner/Desktop/switchboardv2/switchboard/modules/webapp/blueprint/orchestrator/)
  Orchestrator support files: routing-guide.md, worker-rules.md, dispatch/*.bat scripts.
  Copied to project on first activation of orchestrator mode.

## PlatformIO-Specific Context

This system now knows how to find PlatformIO in several ways:
- explicit `platformIoExePath` in ESP32 module settings
- common local PlatformIO install locations
- `pio` on PATH as fallback

This was important because the user’s environment did not expose `pio` on PATH even though PlatformIO was installed.

The current implementation already found:
- `C:\Users\Owner\.platformio\penv\Scripts\pio.exe`

Do not regress this.

Also important:
- upload and serial monitor actions must launch the resolved executable path directly
- they must not fall back to blindly running plain `pio` in a spawned terminal

That bug already happened once and was fixed.

## Project Index / Import Portability Context

Imported projects are stored in:
- `data/project-index.json`

Current rule:
- if an imported project is inside the Switchboard tree, store it relative to platform root when possible
- if it is outside, absolute path is acceptable
- missing external paths should fail soft and not crash project discovery

This was changed specifically because the user will move this workspace between locations and computers.

## Current User Expectations

The user cares about:
- keeping things organized
- avoiding brittleness as the system grows
- avoiding giant scripts
- avoiding path assumptions that break when the project moves
- keeping the TUI practical, not decorative only
- using specialist blueprints instead of forcing one blueprint to do everything

The user also likes:
- green terminal theme
- keyboard-driven workflow
- visible state in the header
- practical signals in the UI, not meaningless status text

## What A New AI Should Avoid

Do not:
- reintroduce absolute path assumptions
- push ESP32-specific hacks into generic core files unless justified
- push webapp-specific hacks into generic core files unless justified
- add blocking message screens for ordinary success/info feedback
- undo the PlatformIO executable resolution logic
- assume the orchestrator blueprint should be part of the default ESP32 blueprint
- collapse modular menus/actions back into one giant script
- revert user-facing TUI behavior casually without reason
- manually edit AGENTS.md inside webapp projects — that file is owned by Switchboard mode-switching
- add per-tool AI flags outside of `run-ai.ps1` — keep all tool-specific flag logic in one place
- save non-ASCII characters (em dashes, curly quotes, etc.) in PowerShell files — they cause parse errors

## Recommended Next Work

The best next step is not broad architecture redesign.

For ESP32:
- continued real-world use of the ESP32 module
- collect friction from actual projects
- record it in `PRE-ESP32-PLAN.md`
- fix high-signal issues as they appear

For webapp:
- real-world use on an actual web project
- validate that Run AI, dev, and test actions work correctly
- validate mode switching works cleanly across multiple mode changes
- fix any friction discovered during real use

Likely future work areas:
- validate both modules on real projects
- decide when each module feels stable enough
- then either:
  - improve the python module scaffold into a real module
  - or add optional higher-level features to existing modules

## Handoff Summary

If you are a new AI:
- this project is a modular PowerShell TUI host system
- ESP32 is the first serious module and is working in real testing
- webapp is now fully implemented with basic/orchestrator mode switching and AI runner
- portability across folder moves and computers matters
- the system should stay modular
- AGENTS.md inside webapp projects is owned by Switchboard mode-switching — do not edit it directly
- read the overview, plan, core runtime files, and the relevant module files before changing architecture
- prefer real-use refinements over speculative rewrites
- avoid saving non-ASCII characters in PowerShell files — em dashes and curly quotes cause parse errors
