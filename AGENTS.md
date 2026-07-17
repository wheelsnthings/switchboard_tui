# Switchboard - Agent Startup Instructions

This file tells you what to read before making any changes to Switchboard.

Read this file first. Then read the files listed below before writing any code.

---

## What Switchboard Is

Switchboard is a Windows-first PowerShell TUI platform.

It is a reusable host system that manages different project types through a module system.

It is not a single app. It is a platform that hosts specialist modules.

Active modules:
- `esp32` - PlatformIO firmware development
- `webapp` - Web application development with basic/orchestrator mode system
- `general` - General-purpose structured AI work with basic/orchestrator mode system
- `python` - Python project scaffolding with run/test actions
- `machine_retrofit` - structured machine retrofit and reverse-engineering projects
- `maintenance_knowledge` - standalone maintenance knowledge workspace
- `meeting_archive` - standalone meeting archive workspace
- `priority_workspace` - standalone meeting intake and priority tracking workspace
- `remarkable_sync` - standalone reMarkable sync workspace

The platform is located at:
- install root: use the current Switchboard repo/install folder on this machine
- workspace root: resolved by `Get-WorkspaceRoot` from `config/local.json`
- active repo root: the folder that contains this `AGENTS.md`
- current git remote: `https://github.com/wheelsnthings/switchboard.git`
- default branch: `main`

GitHub sync note:
- the repo can be pushed to and pulled from GitHub
- if a push or pull fails due to network restrictions in the local agent sandbox, retry it with escalated permissions instead of assuming the remote is broken

Path note:
- all file paths listed below are relative to the active repo root unless stated otherwise
- if any listed path is missing, locate the active Switchboard repo first, then continue from there

---

## Critical Rules Before You Start

**1. Portability is non-negotiable.**
Do not hardcode paths tied to a specific user, machine, or folder location.
Use `[Environment]::GetFolderPath()` for user-specific paths.
Use platform and workspace root helpers from `app/core/filesystem.ps1` for install, project, data, log, and module workspace paths.

**2. Keep things modular.**
Module-specific logic belongs in the module, not in core.
Do not push ESP32 or webapp behavior into generic core files.

**3. No non-ASCII characters in PowerShell files.**
Em dashes, curly quotes, and other non-ASCII characters cause PowerShell parse errors.
Use plain ASCII alternatives in all `.ps1` files.

**4. Do not manually edit AGENTS.md inside webapp projects.**
That file is owned by Switchboard's mode-switching system.
Switchboard writes it from blueprint templates when the user switches modes.

**5. Do not add blocking message screens for ordinary feedback.**
Normal success/info messages use the TUI notification row, not modal screens.
Only use `Show-Message` for errors that require user acknowledgment.

---

## What To Read First

Read these in order before making changes.

All paths below are relative to the active repo root.

### Platform overview

1. `AI-HANDOFF.md` - Full context on the project, architectural decisions, and what to avoid
2. `SYSTEM-OVERVIEW.md` - Architecture overview
3. `app/bootstrap.ps1` - Entry point and startup sequence
4. `app/core/app.ps1` - Main loop, key handling, redraw control
5. `app/core/renderer.ps1` - Header, menus, notifications, prompts
6. `app/core/filesystem.ps1` - Platform paths, project index, JSON IO, portability helpers
7. `app/core/modules.ps1` - Module manifest loading and validation
8. `app/core/terminal.ps1` - Side-launched terminal behavior
9. `app/core/state.ps1` - App state, blink settings, header values, notification state

### If working on the ESP32 module

10. `modules/esp32/module.ps1`
11. `modules/esp32/actions/settings-helpers.ps1`
12. `modules/esp32/actions/upload.ps1`
13. `modules/esp32/actions/serial-monitor.ps1`
14. `modules/esp32/menus/project.ps1`
15. `modules/esp32/menus/settings.ps1`

### If working on the webapp module

10. `modules/webapp/module.ps1`
11. `modules/webapp/actions/settings-helpers.ps1`
12. `modules/webapp/actions/settings-menu-actions.ps1` - includes mode switching logic
13. `modules/webapp/actions/run-ai.ps1` - AI tool launch with per-tool flags
14. `modules/webapp/actions/create-project.ps1`
15. `modules/webapp/menus/project.ps1` - dynamic mode indicator UI
16. `modules/webapp/menus/settings.ps1`
17. `modules/webapp/blueprint/AGENTS.md` - basic mode template
18. `modules/webapp/blueprint/agents-orchestrator.md` - orchestrator mode template
19. `plans/WEBAPP-PLAN.md` - design decisions and rationale

---

## How The Module System Works

Each module has:
- `module.ps1` - manifest returning a hashtable with Id, ActionsRoot, MenusRoot, BlueprintRoot, ProjectsRoot, factories
- `actions/register.ps1` - dot-sources action files and calls `Register-ModuleAction` for each action
- `menus/` - menu factory functions
- `actions/` - action handler functions
- `blueprint/` - files copied when a new project is created

Modules are loaded by `app/core/modules.ps1` at startup.

Actions are invoked by id through `Invoke-ActionById`.

---

## How The Webapp Mode System Works

Webapp projects have two modes: `basic` and `orchestrator`.

The mode is stored in the project settings JSON and in the project's `AGENTS.md` file.

`AGENTS.md` is the single authority on which mode an AI should operate in.
Switchboard writes it from blueprint templates when the user switches modes.

On project creation:
- `blueprint/AGENTS.md` is copied to the project root (basic mode)
- `blueprint/context.md` is copied with `{{PROJECT_NAME}}` and `{{CREATED_DATE}}` substituted

On switching to orchestrator mode:
- `blueprint/agents-orchestrator.md` is written to the project root as `AGENTS.md`
- `blueprint/orchestrator/` is copied to the project's `orchestrator/` subfolder (first activation only)

On switching back to basic:
- `blueprint/AGENTS.md` is written to the project root as `AGENTS.md`
- The `orchestrator/` folder stays in place but is not referenced by AGENTS.md

---

## Common Patterns

**Loading settings in an action:**
```powershell
. (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')
$settings = Get-WebAppProjectSettingsData -ProjectPath $projectPath
```

**Showing a timed notification:**
```powershell
Set-TuiNotification -Message "Done: $projectName" -DurationMs 3000
```

**Launching a command in a side terminal:**
```powershell
Start-PlatformTerminalCommand -Command "cd '$projectPath' && npm run dev" -Title "Dev: $projectName"
```

**Replacing the current menu:**
```powershell
Replace-CurrentMenu -Menu (New-SomeMenuDefinition)
```

---

## What Not To Do

- Do not hardcode paths like `C:\Users\<user>\...`
- Do not put module logic in `app/core/` files unless it is truly platform-wide
- Do not use em dashes or curly quotes in `.ps1` files
- Do not manually write to AGENTS.md inside webapp projects
- Do not add blocking `Show-Message` calls for success or info feedback
- Do not collapse action files into one giant script
