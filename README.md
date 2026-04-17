# Switchboard

Switchboard is a modular Windows-first PowerShell TUI platform for managing different project types from one central menu system.

It is the active project in this workspace. Older platform iterations, examples, and blueprint references are kept outside this folder as archived reference material.

## Current Scope

- modular host TUI shell
- shared core for rendering, navigation, actions, filesystem browsing, windows, and terminal launch
- module system for project-type-specific workflows
- starter modules for `esp32`, `webapp`, `general`, and `python`
- project creation from module blueprints
- reusable directory browser and file operations

## Main Docs

- [SYSTEM-OVERVIEW.md](./SYSTEM-OVERVIEW.md)
  - first-stop overview of what Switchboard is and how it is organized
- [PRE-ESP32-PLAN.md](./plans/PRE-ESP32-PLAN.md)
  - current hardening backlog and pre-ESP32 review notes

## Run

```bat
launch.bat
```

## Current Direction

The platform foundation is already in place.

The next major goal is to validate the shell and finish the first real workflow-heavy module:
- `esp32`

That means the main work now is:
- closing remaining platform rough edges
- validating ESP32 workflows against real PlatformIO projects and hardware
- keeping the modular structure intact while doing it
