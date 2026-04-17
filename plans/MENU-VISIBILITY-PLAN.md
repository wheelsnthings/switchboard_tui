# Menu Visibility Plan

This file records the agreed design direction for a user-configurable menu visibility system in Switchboard before implementation begins.

The goal is to let different users tailor the visible menu surface without changing the underlying platform structure or module availability.

---

## Background

Switchboard is growing into a reusable host platform with multiple top-level menus and multiple project-type modules.

As more features and modules are added, different users may want different levels of UI surface:

- one user may want to hide `Project Types` from the main menu
- another may want to keep `Project Types` visible but hide specific module entries such as `esp32`
- another may only want `webapp` and `python` visible

This is a UI customization problem, not a module-loading problem.

The visibility system should let users hide menu entries from view while preserving the underlying platform architecture.

---

## Decision

Menu visibility will be implemented as a persisted UI preference system.

It will:

- live in app state persistence
- be keyed by stable menu item ids, not visible labels
- control whether a menu item is rendered
- not disable or unload modules

Hidden items are a presentation preference only.

They are not a security boundary and they do not alter module registration.

---

## Scope For Phase 1

Phase 1 should be intentionally narrow.

It should support visibility toggles for:

- main menu entries
- project type/module entries inside `Project Types`

This means the first implementation should cover:

- `Directories`
- `Project Types`
- `Global Settings`
- `Close Switchboard`
- individual module entries such as `esp32`, `webapp`, and `python`

Phase 1 should not yet attempt to support:

- every action in every module menu
- per-project action visibility
- arbitrary nested visibility across the whole application

That broader system can be considered later if the first phase proves useful.

---

## Persistence Model

Visibility preferences should be stored in the persisted app state file rather than in module settings or global settings JSON.

Reason:

- this is UI state, not project or module configuration
- the existing app state persistence already stores UI-related state
- this keeps the concern close to the TUI shell

Recommended persisted shape:

```json
{
  "SectionStates": {},
  "MenuVisibility": {
    "main.directories": true,
    "main.project-types": true,
    "main.global-settings": true,
    "main.close-switchboard": true,
    "project-types.esp32": true,
    "project-types.webapp": true,
    "project-types.python": true
  }
}
```

Missing keys should default to visible.

---

## Stable Visibility Keys

Visibility must be keyed by stable ids, not labels, because labels may change over time.

Recommended keys for phase 1:

### Main menu

- `main.directories`
- `main.project-types`
- `main.global-settings`
- `main.close-switchboard`

### Project types

- `project-types.esp32`
- `project-types.webapp`
- `project-types.python`

Module entries should derive their visibility key from module id:

- `project-types.$moduleId`

---

## UI Model

Visibility should be managed through dedicated settings menus rather than inline edit prompts.

### Main menu visibility settings

The global settings area should expose a submenu such as:

- `Main Menu Visibility`

That menu should contain a `Visibility` section listing toggleable main-menu items.

### Project types visibility settings

The `Project Types` menu should include a settings entry at the bottom such as:

- `Project Types Settings`

Inside that menu, a `Visibility` section should list the available module entries.

---

## Visual Toggle Style

Toggle state should be shown with the same visual language already used elsewhere in the TUI:

- solid block means visible
- faded block means hidden

Recommended rendering pattern:

- `█ Directories`
- `░ Project Types`

The item itself acts as the toggle action.

Selecting it flips the visibility state and rebuilds the current settings menu so the indicator updates immediately.

---

## Behavior Rules

### Default behavior

- all items are visible by default
- hidden items are omitted from rendered menus

### Safety rule

The system should avoid allowing a menu to hide every item needed to navigate sensibly.

For phase 1, the simplest acceptable rule is:

- allow all configured items to be hidden except that at least one main-menu item should remain visible

If enforcing that in code complicates the first pass too much, the fallback is:

- prevent hiding `Close Switchboard`

This point should be finalized before implementation.

### Dynamic module entries

The `Project Types` visibility settings menu should only list currently registered modules.

If a module is removed later, its saved visibility key can remain in persisted state harmlessly until cleanup is added.

---

## Shared Helper Design

This should be implemented with shared helpers instead of scattered one-off checks in menu builders.

Recommended helper responsibilities:

- read current visibility settings
- resolve default visible state for missing keys
- write updated visibility values back to persisted app state
- test whether a given keyed item should be rendered

Possible helper names:

- `Get-MenuVisibilitySettings`
- `Test-MenuVisibilityEnabled`
- `Set-MenuVisibilityEnabled`

These helpers should live in the core runtime/state layer rather than in a specific module.

---

## Menu Integration Plan

### Main menu integration

`app/menus/main.ps1` should build its items conditionally based on the visibility helpers.

### Project types integration

`app/menus/project-types.ps1` should:

- build module entries conditionally using `project-types.$moduleId`
- append a settings entry near the bottom

### Settings menu integration

`app/menus/settings.ps1` or related new settings menu files should expose the visibility submenus.

The settings menus themselves should remain visible regardless of visibility state so the user can recover hidden items.

---

## Initial Implementation Notes

This feature should preserve current project constraints:

- keep PowerShell files ASCII-only
- keep the implementation modular
- avoid turning menu-building code into duplicated conditional spaghetti
- use persisted UI state, not hardcoded per-user assumptions

The system should feel like a clean TUI preference layer, not a hacked-on set of special-case menu exceptions.

---

## Finalized Decisions

The following decisions are now considered the implementation target for phase 1.

### Safety rule for main menu visibility

Phase 1 will use the simpler and safer rule:

- `Close Switchboard` always remains visible

This avoids the risk of leaving a user in a state with no obvious top-level recovery path while keeping the implementation straightforward.

Other main-menu items may be hidden.

### Labels for settings entries

The settings-entry labels are finalized as:

- `Main Menu Visibility`
- `Project Types Settings`

Inside those menus, a `Visibility` section should contain the toggle items.

### Settings menu structure

The visibility settings menus should use section headers.

Phase 1 should include:

- a `Visibility` section

This keeps the new settings menus visually consistent with the rest of the TUI.

### Hidden module discoverability

Hidden module entries will not have a separate alternate discovery path in phase 1.

Recovery path is:

- open `Global Settings`
- open `Main Menu Visibility` if needed
- or open `Project Types`
- then open `Project Types Settings`

This is acceptable for phase 1 because menu visibility is a user preference, not an accidental hidden-state system.

### Default rendering rule

Missing visibility keys default to visible.

This means:

- newly added menu entries appear automatically unless the user explicitly hides them later
- stale missing keys do not break menu rendering

### Toggle interaction rule

Each visibility row acts as a direct toggle.

Selecting a row should:

- flip the persisted visibility state
- rebuild the current visibility settings menu immediately
- update the block indicator in place

No confirmation prompt is needed for phase 1.

### Phase 1 scope lock

Phase 1 remains limited to:

- main-menu item visibility
- project-types/module-entry visibility

Do not extend phase 1 to:

- module project menus
- per-project workflows
- browser menus
- file-action menus
- arbitrary nested action visibility

Those can be considered later after real use.
