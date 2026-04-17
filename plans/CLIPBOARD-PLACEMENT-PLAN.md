# Clipboard Placement Plan

This file records the agreed design direction for Switchboard's shared clipboard placement workflow before implementation begins.

It is intentionally separate from module plans because this change belongs to the shared browser and file-management layer.

---

## Background

The current directory browser clipboard flow works, but it forces one specific paste behavior:

- `Ctrl+Y` stages the selected file or folder in the internal clipboard
- the user navigates to a destination directory
- `Ctrl+N` opens the create menu
- the menu offers a single paste action when the clipboard is populated
- that paste action always prompts for a new name before copying

Current behavior is defined primarily in:

- `app/actions/files/copy-item.ps1`
- `app/actions/files/paste-item.ps1`
- `app/menus/create-item.ps1`

This is functional, but it collapses several different intents into one path.

The user wants the destination workflow to support:

- copy exact
- copy with rename
- move exact
- move with rename

without losing the current rename-on-insert behavior that already works well.

---

## Decision

Keep the source-side interaction simple:

- `Ctrl+Y` remains the single source-side staging action

Move the actual operation decision to the destination side:

- `Ctrl+N` in a destination directory opens the create/place workflow
- placement behavior is chosen there, not at source selection time

This means the internal clipboard should be treated as a staged-item buffer, not as a strict copy-only clipboard in the filesystem sense.

---

## UX Model

### Source step

`Ctrl+Y` stores the currently selected item in the internal clipboard.

Clipboard state remains neutral and should continue to store only source metadata:

- `Path`
- `IsDirectory`
- `Name`

It should not store operation mode such as copy or move.

### Destination step

`Ctrl+N` in a directory opens the existing create menu.

When the clipboard is populated, the create menu should expose a placement entry that opens a second menu rather than immediately executing a paste action.

Recommended label:

- `Place Staged File`
- `Place Staged Folder`

### Placement menu

The placement menu should offer these four actions:

- `Copy Exact`
- `Copy With New Name`
- `Move Exact`
- `Move With New Name`

This keeps operation choice and naming policy explicit and visible.

---

## Why This Shape

This model was chosen because it keeps the workflow consistent:

- select source
- stage source
- navigate to destination
- choose how to place it

It also preserves the current rename behavior while adding a direct exact-placement path and a move path.

Other approaches were considered and rejected:

- making blank input mean "paste exact"
- automatically pasting with the original name and only prompting on conflict
- encoding copy or move mode into the clipboard at source time
- adding a separate source-side cut workflow first

Those alternatives either hide important behavior, overload the prompt semantics, or create more hidden state than necessary.

---

## Behavior Rules

### Exact placement

`Copy Exact` and `Move Exact` use the staged item's original name.

If an item with that name already exists in the destination:

- fail without overwrite
- show a clear notification such as `An item with that name already exists.`

Do not auto-generate names like `copy`, `copy 2`, and so on.

### Rename placement

`Copy With New Name` and `Move With New Name` prompt for a valid new target name.

This should reuse the current validation rules:

- no invalid path characters
- no path separators
- no traversal segments
- no reserved Windows device names

### Move behavior

Move should be implemented as a real relocation of the staged item, not copy-then-leave-source-in-place.

After a successful move:

- the destination browser should refresh
- the staging buffer should be cleared so stale source paths are not left in the clipboard

### Copy behavior

After a successful copy:

- the destination browser should refresh
- the staged item may remain in the clipboard for repeated placement unless later UX testing suggests otherwise

---

## Structural Plan

The change should stay in shared browser/filesystem code and not leak into module-specific code.

Likely edit surface:

- `app/menus/create-item.ps1`
- `app/core/menus.ps1`
- `app/actions/files/paste-item.ps1`

Likely additions:

- a new placement-options menu definition in `app/menus/`
- either a generalized placement action or a small helper split that separates:
  - target-name resolution
  - operation execution

Preferred responsibility split:

- clipboard object: what item is staged
- create menu: entry point for create/place actions
- placement menu: choose operation and naming policy
- placement action/helper: validate target and execute copy or move

---

## Finalized Decisions

The following decisions are now considered the implementation target unless later real-world usage exposes a strong reason to revise them.

### Menu labels

The create menu should expose a placement entry using the staged item type:

- `Place Staged File`
- `Place Staged Folder`

The placement menu should use these labels:

- `Copy Exact`
- `Copy With New Name`
- `Move Exact`
- `Move With New Name`

These labels were chosen because they are explicit about both operation and naming policy.

### Clipboard retention

Clipboard retention behavior is finalized as:

- after a successful copy, keep the staged item in the clipboard
- after a successful move, clear the staged item from the clipboard

This supports repeated copy placement while preventing stale moved paths from remaining staged.

### Conflict handling

Conflict handling is finalized as:

- exact-name conflicts hard-fail
- rename flows also hard-fail if the entered name already exists
- no overwrite flow
- no automatic suffix generation

This keeps the behavior predictable and conservative.

### Post-action navigation

Post-action behavior is finalized as:

- after a successful operation, return to the nearest directory browser
- refresh the destination browser from disk using the existing refresh helpers
- do not leave the user sitting inside the placement menu after success

This matches the existing create and paste flow style.

### Move semantics

Move is finalized as a destination-side placement option rather than a source-side cut mode.

For this phase:

- `Ctrl+Y` remains the only staging action
- move is selected only from the destination placement menu
- no separate cut shortcut is introduced yet

This keeps the source-side interaction simple while still supporting relocation.

### Scope control

The initial implementation should stop at the agreed placement workflow.

Do not add any of the following in the same change unless a clear issue appears during implementation:

- overwrite prompts
- auto-generated duplicate names
- source-side cut mode
- extra confirmation step for move
- bulk multi-select clipboard behavior

---

## Implementation Notes

The following constraints from project guidance still apply:

- keep PowerShell edits ASCII-only
- keep the change modular
- avoid pushing browser-specific behavior into unrelated core files
- preserve the current non-blocking notification style
- preserve portability and existing shared path helpers

This should be treated as a shared platform refinement, not as a module-specific feature.
