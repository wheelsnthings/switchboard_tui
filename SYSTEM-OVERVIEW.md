# Switchboard System Overview

This file explains what this system is, why it exists, how it is organized, and how it is intended to grow.

If another AI or developer is dropped into this project, this is the first file they should read.

## What This System Is

This is **Switchboard**, a Windows-first PowerShell TUI platform for managing many different kinds of projects from one central menu system.

It is not a single project blueprint.
It is a host platform that contains:
- a reusable TUI shell
- project-type-specific modules
- project-type-specific blueprints
- shared launch and workflow tools

The current direction is:
- one central Switchboard platform
- multiple specialist project modules
- one specialized blueprint per project type
- an external workspace that survives install-folder updates

Examples of intended project types:
- ESP32 / firmware
- web apps
- Python programs
- machine retrofit / reverse engineering work
- standalone operational workspaces such as meeting archives, priority tracking, maintenance knowledge, and reMarkable sync
- PowerShell TUI systems
- CLI tools
- file organization / automation systems

## Why This Exists

The original idea was to make one orchestrator blueprint work for every kind of project.

That turned out to be too broad.
Different project types need different workflows:
- ESP32 needs upload, serial monitor, board settings
- web apps need dev/test/build/runtime verification
- Python needs venv/run/test patterns
- PowerShell TUI work is Windows-specific

So the better design is:
- Switchboard is the reusable outer system
- each project type gets its own specialist blueprint and module behavior

This keeps the system maintainable and prevents one giant universal template from turning into a mess.

## Primary Goals

1. Keep the TUI modular and expandable.
2. Avoid a single giant `menu.ps1` that becomes brittle.
3. Allow new project types to be added without rewriting the core.
4. Provide a strong interactive shell for project browsing, file operations, settings, and project launch workflows.
5. Support multiple monitors cleanly.
6. Keep the visual style consistent: green terminal UI, ASCII header, operational/control-panel feel.
7. Make it easy to duplicate blueprints into real projects.
8. Keep the architecture easy for another AI to understand and extend.
9. Keep user data outside the install folder so future updates can replace the system without moving projects.

## Design Principles

### 1. Keep the core small

The core should only own:
- startup
- rendering
- keyboard input
- menu stack
- action dispatch
- shared state
- logging and error handling
- shared window, screen, terminal, filesystem, and browser helpers

The core should not own project-type-specific behavior.

### 2. Menus are separate from actions

Menus define what is shown.
Actions define what happens.

This prevents large hardcoded control flow from growing inside the renderer or input loop.

### 3. Modules own their own complexity

Each project type should be able to define:
- its own actions
- its own settings
- its own blueprint
- optionally its own menus and menu factories

This keeps `esp32` complexity from leaking into `webapp`, and so on.

### 4. User data lives in the workspace

The install folder owns code, assets, blueprints, schemas, default settings, and template workspace files.

The workspace owns live projects, runtime settings, logs, custom directories, module workspaces, generated indexes, caches, and user files.

By default, a blank `config/local.json` workspace path resolves to a sibling `switchboard_workspace/` folder next to the install folder.

### 5. Filesystem browsing must be deferred

Drive and folder browser menus must not prebuild child folder submenus while rendering parent menus.

Correct behavior:
- `Directories` discovers roots like `C:\`, `D:\`, and USB drives
- selecting `C:\` is the first moment `C:\` is read
- selecting a child folder is the first moment that child folder is read

This prevents freezes and unwanted early directory scans.

### 6. Directory browsing must be one-level only

The browser should never recursively scan a whole tree just to open a folder.

Correct behavior:
- list only direct children of the selected folder
- do not recurse
- optionally cap item count for large folders

This protects the TUI from freezing on roots like `C:\`.

## Current Project Structure

```text
switchboard/
  launch.bat
  README.md
  SYSTEM-OVERVIEW.md
  AGENTS.md
  AI-HANDOFF.md

  assets/
    ascii/
      logo.txt
      README.md

  app/
    menu.ps1
    bootstrap.ps1

    core/
      app.ps1
      actions.ps1
      browser.ps1
      filesystem.ps1
      logging.ps1
      menus.ps1
      navigation.ps1
      renderer.ps1
      state.ps1
      terminal.ps1
      window.ps1

    menus/
      main.ps1
      project-types.ps1
      settings.ps1
      directories.ps1
      directory-browser.ps1
      file-open.ps1
      create-item.ps1
      delete-item-confirmation.ps1
      delete-custom-directory-confirmation.ps1

    actions/
      app/
      browser/
      directories/
      files/
      project/
      settings/

  modules/
    esp32/
    webapp/
    general/
    python/
    machine_retrofit/
    maintenance_knowledge/
    meeting_archive/
    priority_workspace/
    remarkable_sync/

  data/
    module-settings/

  config/
    local.example.json
    local.json       (created locally, ignored by git)
```

Default external workspace layout:

```text
switchboard_workspace/
  data/
    app-state.json
    global-settings.json
    project-index.json
    custom-directories.json
    module-settings/
    webapp-launchers.json

  projects/
    esp32/
    webapp/
    general/
    python/
    machine_retrofit/

  module-workspaces/
    maintenance_knowledge/
    meeting_archive/
    priority_workspace/
    remarkable_sync/

  logs/
    tui-error.log
    tui-action.log
```

## What The Main Areas Do

### `app/core/`

Shared platform mechanics.

Important files:
- `app.ps1`: main runtime loop
- `renderer.ps1`: screen drawing, prompts, cursor behavior
- `state.ps1`: shared runtime state and persisted UI section state
- `actions.ps1`: core action registry plus module action loading
- `menus.ps1`: menu builder entry points and section helpers
- `window.ps1`: screen, monitor, and window movement
- `terminal.ps1`: launching terminal windows on chosen screens
- `browser.ps1`: reusable filesystem browsing logic
- `filesystem.ps1`: shared path, validation, file, and JSON helpers

### `app/menus/`

Menu definitions and menu builders.

These files describe what screens exist and what items they contain.

### `app/actions/`

Behavior handlers.

These files do the work triggered by menu items or keyboard shortcuts.

### `modules/`

Project-type-specific areas.

Each module owns:
- module metadata
- action registration
- workflow actions
- schema
- blueprint

Standalone workspace modules also include `workspace/` template files. These are copied into the live external workspace only when missing and should not overwrite user files.

### External `projects/`

Actual project instances created from module blueprints live under the workspace, not under the install folder.

### External `data/`

Persistent local TUI data and settings live under the workspace.

Tracked defaults live in install-folder `data/module-settings/`.

Menu visibility is stored in workspace `data/app-state.json`. Startup seeds missing visibility keys, so existing user choices survive updates while new main-menu or module entries appear by default until the user hides them.

### External `module-workspaces/`

Standalone module user data lives here. Template files are seeded from `modules/<module>/workspace/`.

### `assets/ascii/`

Reusable ASCII UI assets such as:
- logo
- future toggles
- future status indicators
- future dividers and panels

## Current UI And Interaction Model

The TUI currently supports:
- green-on-black visual style
- ASCII logo centered at top
- animated block cursor
- arrow-key navigation
- monitor-aware main window placement
- menu scrolling for large item lists
- section headers and collapsible groups
- persisted section open and closed state
- path-aware `Ctrl+T` terminal opening

Navigation:
- `Up/Down`: move
- `Enter/Right`: select
- `Backspace/Left`: go back
- `Esc/Q`: exit

Browser shortcuts:
- `Ctrl+T`: open terminal at current menu path
- `Ctrl+Y`: copy selected file or folder into the internal clipboard
- `Ctrl+N`: open create or paste menu in browser context
- `Ctrl+Backspace`: delete or remove flows in supported contexts

## Current Filesystem Browser Capabilities

The reusable browser system currently supports:
- scanned root drives in `Directories`
- saved custom directories
- one-level directory browsing
- `[DIR]` prefix for folders
- file submenu
- open in Windows
- open in TUI using `micro`
- copy
- paste copied file or folder with rename-on-insert
- create file
- create folder
- delete file or folder with confirmation
- remove saved custom directory with confirmation

The browser also distinguishes:
- empty directories
- drive-not-ready roots
- enumeration failures

Important implementation detail:
- the browser is shared and should be reused for project file browsing too

## Multi-Monitor Behavior

The main TUI window is intended to:
- open on the center screen when 3 or more monitors are present
- open on the left screen when 2 monitors are present
- open on the only screen when 1 monitor is present

Additional terminals and editor windows can be opened on the left or right screen depending on the workflow.

## Why The Layout System Has Padding And Cursor Offsets

The menu and cursor alignment needed explicit controls because terminal row math became fragile once:
- the ASCII header was added
- scrolling was added
- the cursor was animated independently

So the system supports:
- global header padding
- global menu padding
- global cursor row offset
- per-menu `TopPadding`
- per-menu `CursorOffset`

This exists on purpose.
It is there because terminal rendering and cursor alignment drifted during development and needed an explicit calibration system.

## Important Development Lessons Already Learned

1. Do not prebuild filesystem submenus.
   Defer folder opening until selection time.

2. Do not recursively scan trees for browsing.
   Only enumerate one level at a time.

3. Mutation actions should refresh menus from disk.
   Do not try to patch visible item lists in place.

4. Prompt-based input needs its own render flow.
   Raw `Read-Host` inside the active TUI screen looks like a freeze.

5. Screen and terminal placement should use shared helpers.
   Reuse proven launch logic instead of inventing one-off paths repeatedly.

6. Keep browser functionality modular.
   Do not push file-manager behavior into the main input loop if it can live in actions, menus, and browser helpers.

7. Validate module contracts at startup.
   Broken module paths or missing action registrations should fail early.

## Current State Of The System

Right now this is a working foundation, not a finished platform.

What is already strong:
- modular core structure
- reusable browser system
- multi-monitor support
- file operations
- dynamic root scanning
- custom directories
- module-owned action loading
- module path and contract validation at startup
- settings file initialization for global, module, and project settings
- transactional project creation with rollback
- UTF-8 no-BOM writes for platform-managed text and JSON files
- clean separation between core, menus, actions, modules, and assets

What still needs to grow:
- richer module-specific workflows
- ESP32 module end-to-end validation in real projects
- broader settings UX beyond raw JSON entry points for every module
- more polish in browser visuals and separators
- better docs around blueprint and module authoring

## Intended Next Direction

The next major development direction should be:
- keep the shell stable
- stop adding complexity to the core unless it benefits the whole platform
- build one project module end to end

Best next target:
- `esp32`

Why:
- it is one of the most workflow-specific project types
- if the architecture handles ESP32 well, it will likely handle simpler module types too

## How Another AI Should Approach This Project

If another AI is working in this system, it should follow these rules:

1. Read this file first.
2. Read `PRE-ESP32-PLAN.md` before doing platform-hardening work.
3. Preserve the modular structure.
4. Do not collapse behavior back into one giant script.
5. Prefer adding new feature files over expanding core files unless the change is truly platform-wide.
6. Reuse the browser system instead of creating one-off file or folder viewers.
7. Reuse window, terminal, and filesystem helpers instead of duplicating launch or persistence logic.
8. If changing terminal layout or cursor behavior, treat alignment as a calibrated system, not as a casual row tweak.

## Summary

Switchboard is a central TUI platform for many project types.

It exists so the user can manage different kinds of work from one consistent interactive shell while keeping each project type specialized instead of forcing one universal blueprint to do everything.

The platform should stay:
- modular
- Windows-aware
- keyboard-driven
- visually consistent
- safe to expand over time

The architecture matters as much as the features.
This project should keep growing by adding organized feature slices and specialist modules, not by turning the core into a monolith.
