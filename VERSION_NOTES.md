# Version 2.7

## Update Model

- Switchboard now uses an external workspace by default.
- A blank `config/local.json` workspace path resolves to a sibling `switchboard_workspace` folder next to the Switchboard install folder.
- Projects, runtime data, logs, module settings, and menu visibility settings live in the workspace instead of the main Switchboard folder.
- Updating the Switchboard repo should not overwrite workspace files.

## Workspace Templates

- Standalone module workspaces are seeded from module templates into the external workspace.
- Template seeding only adds missing files and folders. Existing workspace files are left alone.
- Module settings are created in the workspace and can be kept across Switchboard updates.

## Menu Settings

- Main menu and project type visibility settings are stored in the workspace.
- New menu visibility keys are added automatically with a visible default when future modules or menu sections are added.
- Existing hidden or visible choices are preserved during updates.

## Cleanup

- Sample projects were removed from the shared Switchboard repo.
- `config/local.json` is ignored so machine-specific workspace paths stay local.
- The repo keeps project and workspace template structure without including personal project data.
