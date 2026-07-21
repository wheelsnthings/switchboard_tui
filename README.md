# Switchboard TUI

Switchboard is a Windows-first PowerShell TUI for organizing different kinds of projects from one central control panel.

This folder is a clean template copy of the platform. It includes the host app, built-in modules, blueprints, and assets, but it does not ship with personal projects or local machine state.

## Folder Handoff

You can duplicate this whole `switchboard_tui` folder and give the copy to another Windows user. Their projects, runtime state, logs, local dependency caches, custom directories, and module workspace data are created locally as they use the TUI.

## Workspace And Updates

Switchboard separates the install folder from live user data.

- The install folder contains the TUI code, modules, assets, blueprints, and defaults.
- The workspace contains projects, runtime settings, logs, custom directories, module workspaces, and generated files.

By default, Switchboard uses external workspace mode. If `workspaceRoot` is blank, it creates a sibling `switchboard_workspace/` folder next to the install folder.

To choose a specific workspace location, edit `config/local.json` and point `workspaceRoot` at an external folder:

```json
{
  "workspaceMode": "external",
  "workspaceRoot": "D:\\SwitchboardWorkspace"
}
```

With an external workspace, you can replace the install folder with a newer Switchboard version while keeping the same workspace folder.

Menu visibility choices are stored in the workspace app state. Existing hidden/visible choices are preserved during updates, and newly added menu/module visibility keys are added automatically as visible defaults.

## Backup Note

Before pulling updates from this repo, back up your local projects to a separate location first.

Switchboard now treats `projects/` as user data, but backing up your projects before updating the system is still the safest practice.

## What It Does

- manages multiple project types from one menu-driven interface
- creates new projects from built-in blueprints
- provides directory browsing, file actions, settings, and terminal launch tools
- supports module-specific workflows for:
  - `esp32`
  - `webapp`
  - `general`
  - `python`
  - `machine_retrofit`
  - `maintenance_knowledge`
  - `meeting_archive`
  - `priority_workspace`
  - `remarkable_sync`

## Run

```bat
launch.bat
```

## Pin To Taskbar

Windows does not reliably pin `.bat` files directly. The easiest taskbar-friendly setup is to make a small `.vbs` launcher, then pin a shortcut to `wscript.exe`.

Create a file such as `Switchboard Launcher.vbs` on your desktop:

```vbscript
Set shell = CreateObject("WScript.Shell")
shell.CurrentDirectory = "F:\switchboard_tui"
shell.Run """F:\switchboard_tui\launch.bat""", 0, False
```

Change `F:\switchboard_tui` to the folder where this repo lives on your machine.

Then create a Windows shortcut with:

- Target: `C:\Windows\System32\wscript.exe`
- Arguments: `"C:\Users\YOUR_USER\Desktop\Switchboard Launcher.vbs"`
- Start in: `C:\Users\YOUR_USER\Desktop`

Pin that shortcut to the taskbar.

## Repo Layout

- `app/` - core TUI platform, renderer, navigation, actions, and menus
- `modules/` - project-type modules and their blueprints
- `assets/` - shared ASCII and visual assets
- `data/module-settings/` - tracked default module settings
- `config/local.example.json` - example local workspace configuration
- `config/local.json` - local workspace location, created on first launch

## Notes

- this project is designed for Windows PowerShell
- local runtime state is intentionally not tracked
- the template starts without bundled user projects
