# Pre-ESP32 Platform Plan

This file captures the platform work that should be completed before building the `esp32` module end to end.

It is based on a detailed review of the current `switchboard` implementation.

## Goal

Prepare the host platform so the first full specialist module can be added cleanly without pushing project-specific complexity back into the core.

The immediate target module is:
- `esp32`

The constraint is:
- improve platform structure first
- avoid letting `esp32` force ad hoc exceptions into core files

## Current Assessment

The platform already has a usable foundation:
- startup/bootstrap works
- menu stack and rendering loop work
- action registry works
- module manifests load correctly
- reusable directory browser exists
- project creation from blueprints exists
- multi-monitor/window helpers exist
- module-owned action registration exists
- module/project/global settings file initialization exists
- sectioned menus and persisted section state exist
- project creation rollback exists
- JSON writes are standardized to UTF-8 without BOM

However, the system is still at the host-shell stage rather than the full module-platform stage.

Main gaps:
- the `esp32` module now has terminal-backed upload and serial-monitor actions, and an initial real hardware test pass succeeded, but it still needs longer-term validation against real projects and repeated use
- settings architecture exists, and ESP32 now has guided settings prompts, but other modules still lean on raw JSON editing
- this plan file itself has accumulated completed hardening work and now needs a clearer current-status split

## Current Status Snapshot

This file now serves two purposes:
- historical record of hardening phases that were identified during review loops
- active checklist for what still needs to be closed before `esp32` is considered end to end

### Effectively Completed In Code

These areas are already reflected in the current `switchboard` codebase even if the older phase text below still reads as future work:
- module contract strengthening
- module-owned action registration
- settings file initialization for global, module, and project settings
- shared mutation refresh and menu recovery helpers
- shared terminal and monitor launch helpers
- sectioned and collapsible menu composition
- module-specific project creation hooks
- UTF-8 no-BOM writes for platform-managed text and JSON files
- create-hook validation and duplicate module validation
- project-name validation and Windows reserved-name validation
- startup path validation for module manifests
- directory enumeration error-state handling
- saved-directory data hardening

### Still Open Or Worth Closing

- keep this file synchronized with the actual code state instead of letting solved phases remain implicitly open
- keep `SYSTEM-OVERVIEW.md` synchronized with the current `switchboard` name and structure
- improve settings UX where raw JSON editing is still too rough for common workflows
- keep message/notification behavior non-blocking so informational feedback does not freeze the TUI loop

## Decision

Before building `esp32` end to end, finish the platform work that makes specialist modules first-class citizens.

Do not treat `esp32` as just another set of buttons attached to the current shell.

## Checklist

### 1. Strengthen the module contract

The current module manifests are useful, but too thin.

Add explicit support for:
- module-owned action registration
- module-owned root menu construction
- module settings schema path
- project settings schema path
- optional project creation hook
- optional project detection or validation hooks

Target outcome:
- the core loads modules
- the modules own their behavior
- the core stops being the default dumping ground for future workflow logic

Likely files involved:
- `app/core/modules.ps1`
- `modules/*/module.ps1`

### 2. Move module action ownership into module folders

Right now, module actions are effectively declared in manifests but fulfilled by core fallback placeholders when no real implementation exists.

That should change.

Needed direction:
- each module should register its own actions from inside its own folder
- placeholder behavior, if needed, should still live in the module area
- the core should not manufacture module workflow handlers dynamically

Target outcome:
- `esp32.upload` belongs to `modules/esp32/`
- `webapp.dev` belongs to `modules/webapp/`
- `python.run` belongs to `modules/python/`

Likely files involved:
- `app/core/modules.ps1`
- `app/core/actions.ps1`
- `modules/*/actions/`

### 3. Formalize settings architecture

The settings model is not ready for `esp32`.

The platform needs a real three-level settings structure:
- global settings
- module settings
- project settings

Needed work:
- define file locations and loading/saving helpers
- define schema expectations
- define default creation behavior for missing settings files
- add at least a minimal interaction path for viewing/editing settings

This does not need a full rich editor yet, but it does need a consistent model.

Target outcome:
- `esp32` can rely on project and module settings instead of hardcoded assumptions

Likely files involved:
- `app/core/filesystem.ps1`
- `app/core/state.ps1`
- `app/core/modules.ps1`
- `app/actions/app/`
- `app/actions/project/`
- `app/actions/settings/`
- `modules/*/schema/`

### 4. Standardize mutation refresh behavior

Mutation flows currently work, but refresh logic is distributed across individual actions.

Examples:
- deleting files/folders
- removing saved directories
- creating files/folders
- paste operations

Needed work:
- add reusable helpers for rebuilding the current menu
- add reusable helpers for rebuilding the nearest ancestor menu of a given type
- normalize stack unwinding after confirmation flows

Target outcome:
- actions do the mutation
- shared helpers handle menu recovery and refresh
- future module flows do not duplicate custom stack-fix logic

Likely files involved:
- `app/core/navigation.ps1`
- `app/core/browser.ps1`
- `app/core/state.ps1`
- mutation actions under `app/actions/`

### 5. Standardize terminal and window launch behavior

The platform has good window and screen helpers, but terminal opening behavior is split across different patterns.

Needed work:
- decide the standard terminal-launch path for the platform
- decide when screen choice is prompted versus automatic
- make project terminal actions use the same screen-aware launch helpers as the TUI file-open flow where appropriate
- keep terminal theming and placement consistent

Target outcome:
- one predictable terminal-launch contract across the platform
- `esp32` workflows can reuse it for shell commands, monitor sessions, and tooling launch

Likely files involved:
- `app/core/terminal.ps1`
- `app/core/window.ps1`
- `app/actions/project/open-terminal.ps1`
- future module workflow actions

### 6. Improve menu composition for richer workflows

The current menu model works, but it is still fairly flat.

Before `esp32`, the platform should better support screens that mix:
- stable actions
- settings entries
- project lists
- file or workflow content

Needed work:
- decide whether to use separators, sections, or richer item metadata
- ensure action zones stay visually distinct from content zones
- preserve current keyboard behavior while making richer screens readable

Target outcome:
- module screens remain clear as they gain more options
- project screens do not become long undifferentiated lists

Likely files involved:
- `app/core/menus.ps1`
- `app/core/renderer.ps1`
- `app/menus/`

### 7. Improve project creation for specialist modules

The current creation flow copies a blueprint and writes a generic metadata file.

That is a good base, but not enough for `esp32`.

Needed work:
- allow a module-specific post-create hook
- optionally initialize settings files from schemas/defaults
- keep the generic copy-blueprint behavior as the common base path

Target outcome:
- new module projects can be initialized correctly without special casing inside the core

Likely files involved:
- `app/actions/project/create.ps1`
- `app/core/modules.ps1`
- `modules/*/module.ps1`
- `modules/*/blueprint/`

## Recommended Order

1. Strengthen the module contract.
2. Move module action ownership into module folders.
3. Formalize settings architecture.
4. Standardize mutation refresh behavior.
5. Standardize terminal and window launch behavior.
6. Improve menu composition for richer workflows.
7. Improve project creation for specialist modules.
8. After those are stable, build `esp32` end to end.

## Execution Plan

This section converts the checklist into an implementation sequence.

The goal is to make each phase independently useful while keeping the changes scoped and reviewable.

### Phase 1. Module Contract And Ownership

Objective:
- make modules first-class runtime units instead of thin metadata records

Primary changes:
- extend the module manifest contract
- load module-owned actions explicitly
- stop relying on core-generated placeholder handlers as the long-term pattern

Files to update:
- `app/core/modules.ps1`
  - expand manifest import validation
  - support optional fields such as action paths, settings schema paths, project creation hooks, and menu factories
  - add helper functions for module-owned action loading
- `app/core/actions.ps1`
  - separate built-in core action registration from module action registration
  - add a module action registration path that can be called during startup
- `modules/esp32/module.ps1`
  - update manifest shape to the stronger contract
- `modules/webapp/module.ps1`
  - update manifest shape to the stronger contract
- `modules/python/module.ps1`
  - update manifest shape to the stronger contract
- `modules/*/actions/`
  - add initial action scripts or stubs owned by the module

Expected result:
- the core knows how to load modules
- the module folders own module workflow actions
- adding new module behavior no longer pushes logic into the core by default

Acceptance check:
- startup still succeeds
- all modules still appear in `Project Types`
- module actions resolve through module-owned registrations

### Phase 2. Settings Foundation

Objective:
- establish the actual settings model before a workflow-heavy module depends on it

Primary changes:
- define how global, module, and project settings are stored and discovered
- add helpers for loading, creating, and saving settings files
- create the minimum action/menu surface needed to inspect or manage them

Files to update:
- `app/core/filesystem.ps1`
  - add reusable helpers for safe JSON file initialization and read/write operations
- `app/core/modules.ps1`
  - expose module settings paths and project settings paths from manifests
- `app/core/state.ps1`
  - add any cached settings state only if needed for runtime behavior
- `app/menus/settings.ps1`
  - evolve from a single “view path” item into a real settings entry menu
- `app/actions/app/open-settings.ps1`
  - change from path display to an actual settings action flow
- `app/actions/project/`
  - add or prepare project settings actions
- `app/actions/settings/`
  - add shared settings actions if needed
- `modules/esp32/schema/`
  - define initial module/project settings schema placeholders
- `modules/webapp/schema/`
  - define initial module/project settings schema placeholders
- `modules/python/schema/`
  - define initial module/project settings schema placeholders

Expected result:
- the platform has a stable settings model
- module and project settings are no longer just future ideas

Acceptance check:
- missing settings files can be created safely
- settings paths are predictable and module-aware
- project and module screens can point to real settings targets

### Phase 3. Mutation Refresh And Navigation Cleanup

Objective:
- remove ad hoc post-mutation menu recovery logic before more workflows are added

Primary changes:
- centralize stack unwinding and menu refresh behavior
- make create/delete/paste/remove flows rebuild menus in a predictable way

Files to update:
- `app/core/navigation.ps1`
  - add helpers such as refresh current menu, refresh ancestor menu by type, pop to menu type, and replace current menu
- `app/core/browser.ps1`
  - move browser-specific refresh logic into shared helpers where appropriate
- `app/core/state.ps1`
  - add only the minimum metadata needed to support refresh targeting
- `app/actions/directories/remove-custom-directory.ps1`
  - replace custom stack surgery with shared helpers
- `app/actions/files/create-file.ps1`
  - use shared refresh helpers
- `app/actions/files/create-folder.ps1`
  - use shared refresh helpers
- `app/actions/files/paste-item.ps1`
  - use shared refresh helpers
- `app/actions/files/delete-item.ps1`
  - use shared refresh helpers

Expected result:
- mutation actions stop owning bespoke recovery logic
- future confirmation or module workflows can reuse the same stack behavior

Acceptance check:
- create/delete/paste/remove flows still work
- browser menus refresh correctly after mutations
- no action needs to manually walk the menu stack in its own custom way

### Phase 4. Terminal And Window Standardization

Objective:
- define one platform-wide terminal launch contract before `esp32` depends on shells and monitor sessions

Primary changes:
- choose the standard terminal launch path
- preserve explicit left/right side choice for terminal sessions
- align project terminal actions with screen-aware helpers
- keep visual theming and placement consistent across launch flows

Files to update:
- `app/core/terminal.ps1`
  - define the primary launch helpers the platform should use everywhere
- `app/core/window.ps1`
  - keep screen targeting consistent with the launch model
- `app/actions/project/open-terminal.ps1`
  - move to the standardized launch helper path
- `app/actions/files/open-in-tui.ps1`
  - align with the same terminal/window expectations if needed

Expected result:
- one coherent rule for how the platform opens terminals
- future `esp32` actions can reuse terminal/session helpers instead of inventing their own

Acceptance check:
- terminal opening still works from browser and project contexts
- left/right screen choice is available where supported
- left/right screen behavior is consistent once chosen
- terminal theming remains aligned with the TUI look

### Phase 5. Menu Composition Upgrade

Objective:
- improve screen readability before richer module workflows are added

Primary changes:
- better distinguish action zones from content zones
- support sections or richer item metadata without destabilizing navigation

Files to update:
- `app/core/menus.ps1`
  - support any new item metadata needed for sections or grouping
- `app/core/renderer.ps1`
  - render grouped sections cleanly
  - preserve current cursor and scrolling behavior
- `app/menus/main.ps1`
  - adjust only if needed for consistency
- `app/menus/project-types.ps1`
  - adjust only if needed for consistency
- `app/menus/directories.ps1`
  - improve section separation if that becomes part of the new model

Expected result:
- module screens can show stable actions and lists without turning into visually flat menus

Acceptance check:
- keyboard navigation still feels identical
- grouped screens remain readable and stable
- no regressions in browser rendering

### Phase 6. Project Creation Upgrade

Objective:
- let project creation stay generic at the core while allowing module-specific initialization

Primary changes:
- add module-specific post-create hooks
- allow settings/default files to be initialized during creation
- keep the shared blueprint-copy path as the common base behavior

Files to update:
- `app/actions/project/create.ps1`
  - support module-specific post-create handling
  - initialize project settings through shared helpers
- `app/core/modules.ps1`
  - expose optional creation hooks from module manifests
- `modules/esp32/module.ps1`
  - declare creation hook if needed
- `modules/webapp/module.ps1`
  - declare creation hook if needed
- `modules/python/module.ps1`
  - declare creation hook if needed
- `modules/*/blueprint/`
  - ensure blueprint structure aligns with the upgraded creation process

Expected result:
- specialist module projects can be initialized correctly without polluting the core

Acceptance check:
- creating a project still works for all current modules
- project metadata and settings files are created consistently
- module-specific creation behavior can be added without changing core project flow again

### Phase 7. ESP32 End-To-End Build

Objective:
- use `esp32` as the first real proof that the platform architecture holds under a workflow-heavy module

Primary changes:
- implement `esp32` module settings
- implement project settings
- implement create/open/browse terminal flows using the finalized platform contracts
- implement upload and serial monitor workflows

Files to update:
- `modules/esp32/actions/`
- `modules/esp32/menus/`
- `modules/esp32/schema/`
- `modules/esp32/blueprint/`
- only platform files that need true platform-wide changes discovered during implementation

Expected result:
- `esp32` becomes the first full specialist module

Acceptance check:
- an ESP32 project can be created from the TUI
- project settings exist and are usable
- upload and serial-monitor actions run through module-owned behavior
- no major `esp32` logic is forced back into shared core files

### Phase 8. JSON Encoding Hardening

Objective:
- make platform-managed JSON files safe for use by PowerShell and non-PowerShell tools

Primary changes:
- stop relying on Windows PowerShell default file encoding for JSON/state files
- standardize platform-owned JSON writes to UTF-8 without BOM or another explicitly chosen encoding

Files to update:
- `app/core/filesystem.ps1`
  - centralize JSON/text file writes used for settings and metadata
- `app/core/state.ps1`
  - write `app-state.json` using the same explicit encoding path
- any actions or helpers that directly write JSON files

Expected result:
- `app-state.json`
- module settings files
- project settings files
- project metadata files
all use a predictable encoding suitable for external tooling

Acceptance check:
- newly written platform JSON files are encoded consistently
- PowerShell still reads and writes them correctly
- external tools do not receive UTF-16 JSON unexpectedly

### Phase 9. Module Contract Validation Hardening

Objective:
- fail early at startup when a module manifest declares required behavior that is not actually registered

Primary changes:
- validate optional-but-declared module hooks during registration
- specifically validate `CreateProjectActionId` when present
- keep startup failures explicit and actionable

Files to update:
- `app/core/modules.ps1`
  - extend startup validation beyond `ProjectActions`
- optionally module manifests if the contract is simplified or renamed

Expected result:
- broken module contracts are caught during platform startup
- users do not discover missing hooks only when they trigger a workflow interactively

Acceptance check:
- valid modules still load cleanly
- invalid module manifests fail with clear startup errors
- declared create hooks are verified at registration time

### Phase 10. Selectable Navigation Polish

Objective:
- keep structured menus readable without letting navigation land on dead rows unnecessarily

Primary changes:
- decide whether separators should remain visible-only or fully skippable during keyboard navigation
- align arrow-key movement with the desired interaction model for sectioned/collapsible menus

Files to update:
- `app/core/menus.ps1`
  - visible row versus selectable row helpers
- `app/core/app.ps1`
  - movement logic
- `app/core/renderer.ps1`
  - only if visual treatment changes

Expected result:
- menu structure remains visible
- navigation feels intentional
- users move through actionable rows and section toggles cleanly

Acceptance check:
- separators do not create confusing dead stops if that behavior is removed
- section headers remain toggleable
- browser and module menus still feel predictable after the navigation change

### Phase 11. Transactional Project Creation

Objective:
- prevent partially created projects from being left behind when creation hooks fail

Primary changes:
- make project creation either complete successfully or roll back cleanly
- define failure behavior for post-create hooks
- keep error handling user-visible and predictable

Files to update:
- `app/actions/project/create.ps1`
  - wrap blueprint copy, metadata creation, settings creation, and module hook execution in a safer flow
- `app/core/filesystem.ps1`
  - add any helper needed for safe rollback or cleanup
- optionally module create hooks if they need clearer expectations

Expected result:
- a failed create flow does not silently leave a broken project skeleton behind
- module post-create hooks can evolve without making project creation fragile

Acceptance check:
- successful creates still work normally
- a failing module create hook produces a clear error
- the target project folder is either complete or cleaned up after failure

### Phase 12. Terminal Launch Success And Failure Signaling

Objective:
- make terminal actions accurately report whether a terminal was actually opened

Primary changes:
- propagate launch success or failure correctly from terminal helpers
- stop reporting “opened terminal” when no terminal window was obtained
- preserve the current side-selection behavior

Files to update:
- `app/core/terminal.ps1`
  - return explicit success/failure from the lower-level launch helpers
- `app/actions/project/open-terminal.ps1`
  - react correctly to failure
- `app/actions/files/open-in-tui.ps1`
  - react correctly to failure if needed

Expected result:
- terminal actions have truthful user feedback
- silent terminal launch failures are reduced

Acceptance check:
- successful launches still show success behavior
- failed launches do not produce false-positive success messages
- file-open and project terminal flows share the same success/failure contract

### Phase 13. Custom Directory Data Hardening

Objective:
- prevent malformed saved-directory data from breaking the Directories flow

Primary changes:
- make custom directory JSON parsing resilient
- fall back safely when `custom-directories.json` is blank, malformed, or partially written
- keep save behavior consistent with the hardened JSON write path

Files to update:
- `app/core/browser.ps1`
  - guard `ConvertFrom-Json`
  - define fallback behavior for invalid data

Expected result:
- the Directories screen still works even if saved-directory data is corrupted
- recovery behavior is safe and predictable

Acceptance check:
- valid saved directories still load normally
- malformed `custom-directories.json` does not crash the browser flow
- fallback behavior is explicit and recoverable

### Phase 14. Section Toggle Selection Behavior

Objective:
- keep collapsible sections fast to reopen and less awkward to use

Primary changes:
- stop moving selection away from the section header immediately after a toggle unless there is a strong reason to do so
- preserve the usability of repeated expand/collapse actions from the same cursor position

Files to update:
- `app/core/menus.ps1`
  - adjust post-toggle selection behavior
- `app/core/app.ps1`
  - only if movement assumptions need to change
- `app/core/renderer.ps1`
  - only if redraw behavior needs adjustment

Expected result:
- toggling a section does not unexpectedly throw the cursor into a different section
- users can collapse and reopen a section immediately from the same header

Acceptance check:
- section headers remain toggleable
- repeated `Enter` or `Right` on the same header can collapse and re-expand the section
- navigation still lands only on intended selectable rows

### Phase 15. Project Creation Error Reporting Cleanup

Objective:
- keep project creation failures understandable even when rollback also fails

Primary changes:
- preserve the original creation error in failure reporting
- include rollback failure details without overwriting the root cause

Files to update:
- `app/actions/project/create.ps1`

Expected result:
- project creation errors remain actionable
- cleanup failures do not hide the original reason creation failed

Acceptance check:
- create-hook failures report the actual hook failure
- rollback failures are still shown when they happen
- combined failure messages remain readable

### Phase 16. Module Contract Field Cleanup

Objective:
- remove or reconcile stale manifest fields so the module contract stays unambiguous

Primary changes:
- decide whether `CreateProjectAction` should be removed or repurposed
- standardize on the actual active field used by project creation
- update manifests and loader defaults accordingly

Files to update:
- `app/core/modules.ps1`
- `modules/*/module.ps1`
- any docs or plans that still refer to the obsolete field

Expected result:
- the module contract is easier to understand
- future module work updates the correct field by default

Acceptance check:
- module manifests use one clear create-hook contract
- startup validation still works
- project creation still uses the intended hook path

### Phase 17. Project Name Validation

Objective:
- prevent unsafe or malformed project names from creating unexpected filesystem paths

Primary changes:
- validate project names before joining them into module project roots
- reject invalid filename characters
- reject path separators, traversal-style input, and other names that escape the intended project directory model

Files to update:
- `app/actions/project/create.ps1`
- optionally shared helpers if name validation should be reused elsewhere

Expected result:
- project creation only accepts safe leaf names
- users cannot accidentally create nested or escaped paths through project naming

Acceptance check:
- valid simple project names still work
- invalid names are rejected with a clear message
- traversal-like names do not create projects outside the intended root

### Phase 18. Duplicate Module ID Detection

Objective:
- fail fast when two module manifests claim the same module ID

Primary changes:
- add duplicate-ID validation during module import
- stop silently overwriting previously loaded modules

Files to update:
- `app/core/modules.ps1`

Expected result:
- the platform startup process rejects ambiguous module identity
- module registration is deterministic and easier to trust

Acceptance check:
- unique modules still load normally
- duplicate IDs fail with a clear startup error

### Phase 19. Module Manifest Path Validation

Objective:
- detect broken module filesystem contracts at startup instead of waiting for runtime workflows to fail

Primary changes:
- validate important declared paths such as blueprint directories, schema files, and action entry paths where appropriate
- decide which paths are required versus optional and enforce that clearly

Files to update:
- `app/core/modules.ps1`
- optionally module manifests if required fields need to become more explicit

Expected result:
- broken module manifests are caught early
- the platform presents a more trustworthy startup state

Acceptance check:
- valid modules still load normally
- missing required paths fail at startup with clear messages
- optional paths continue to behave according to the declared contract

### Phase 20. Non-Selectable Cursor Guard

Objective:
- prevent the animated cursor from blinking on menus that have visible rows but no selectable actions

Primary changes:
- make cursor refresh logic respect selectable rows, not just visible rows
- ensure status-only menus such as missing-path or empty-directory screens stay visually non-interactive

Files to update:
- `app/core/renderer.ps1`
- `app/core/app.ps1`
- optionally menu helpers if a shared selectable-row check is clearer

Expected result:
- the cursor only appears on genuinely interactive rows
- status-only browser screens read as static informational states

Acceptance check:
- normal menus still show the animated cursor correctly
- menus with only separator/status items do not show a selectable cursor
- no regressions in selection redraw behavior

### Phase 21. Saved Directory Path Normalization

Objective:
- prevent duplicate saved-directory entries that differ only by path casing or superficial formatting

Primary changes:
- normalize saved-directory paths before duplicate checks and persistence
- treat Windows-equivalent directory paths as the same saved location

Files to update:
- `app/actions/directories/add-custom-directory.ps1`
- optionally shared filesystem/path helpers if normalization should be reused
- optionally `app/core/browser.ps1` if existing saved data should be normalized on load

Expected result:
- duplicate saved directories are harder to create accidentally
- the Directories menu stays cleaner and more predictable

Acceptance check:
- equivalent paths such as case-only or trailing-slash variants are treated as duplicates
- valid distinct directories can still be saved normally
- existing saved directories still load correctly

### Phase 22. Windows Reserved Name Validation

Objective:
- reject Windows-reserved device names before project, file, or folder creation reaches the filesystem layer

Primary changes:
- extend shared name validation to block names such as `CON`, `PRN`, `AUX`, `NUL`, `COM1`-`COM9`, and `LPT1`-`LPT9`
- reuse the stronger validation in project creation and file/folder creation flows
- keep validation messages clear and user-facing instead of surfacing raw filesystem failures

Files to update:
- `app/core/filesystem.ps1`
- `app/actions/project/create.ps1`
- `app/actions/files/create-file.ps1`
- `app/actions/files/create-folder.ps1`
- optionally `app/actions/files/paste-item.ps1` if the same helper should govern pasted rename targets

Expected result:
- invalid Windows device names are blocked consistently before any filesystem mutation happens
- create flows fail earlier and with clearer messages

Acceptance check:
- reserved device names are rejected for projects, files, and folders
- normal names still pass
- the user sees a validation message rather than a raw `New-Item` failure

### Phase 23. Directory Enumeration Error States

Objective:
- stop misreporting directory access or enumeration failures as ordinary empty directories

Primary changes:
- distinguish successful empty-directory reads from actual enumeration failures
- preserve `Drive Not Ready` behavior while adding a separate error state for access/IO failures
- make the browser menu render a clear non-interactive error row when enumeration fails

Files to update:
- `app/core/browser.ps1`
- `app/menus/directory-browser.ps1`
- optionally shared logging if the failure reason should be persisted

Expected result:
- inaccessible or failed directories no longer look like valid empty folders
- the browser communicates failure states more honestly

Acceptance check:
- real empty directories still show `(Empty Directory)`
- drive-not-ready roots still show the existing drive status
- enumeration failures render an explicit failure state instead of an empty-directory message

### Phase 24. Module File Write Encoding Consistency

Objective:
- keep module-generated starter files aligned with the platform’s UTF-8 no-BOM write contract

Primary changes:
- stop using raw `Set-Content` in module create hooks where platform helpers already exist
- route starter file generation through the shared text-write helper or an equivalent module-safe wrapper
- make module sample hooks model the correct pattern for future module-specific scaffolding

Files to update:
- `modules/esp32/actions/create-project.ps1`
- `modules/webapp/actions/create-project.ps1`
- `modules/python/actions/create-project.ps1`
- optionally `app/core/filesystem.ps1` if a small helper is needed for “write only if missing”

Expected result:
- starter files created by modules use the same encoding behavior as the rest of the platform
- module scaffolding examples no longer reintroduce UTF-16 defaults

Acceptance check:
- generated starter files are UTF-8 no-BOM
- module create hooks still create their starter README files correctly
- future module hooks have a clear shared pattern to follow

## Suggested Implementation Passes

If the work needs to be sliced into reviewable chunks, use this grouping:

1. Phase 1 only: module contract and module-owned action loading.
2. Phase 2 only: settings helpers and schema plumbing.
3. Phase 3 only: mutation refresh cleanup.
4. Phase 4 only: terminal/window standardization.
5. Phase 5 and 6 together if desired: menu composition plus project creation upgrade.
6. Phase 8 and 9 together if desired: persistence/contract hardening.
7. Phase 10 if navigation polish is wanted before module work.
8. Phase 11 and 12 together if desired: project/terminal failure-path hardening.
9. Phase 13 as a small robustness pass.
10. Phase 14, 15, and 16 as UX/contract cleanup.
11. Phase 17, 18, and 19 as validation hardening.
12. Phase 20 and 21 as final polish/hygiene.
13. Phase 22, 23, and 24 as final pre-module hardening.
14. Phase 7 after the platform passes are stable.

## Minimum Safe Stop Points

The platform can be paused safely after:
- Phase 1: modules are structurally healthier
- Phase 2: settings model exists
- Phase 3: mutation flows are cleaner
- Phase 4: shell/terminal behavior is consistent
- Phase 8: JSON/state encoding is hardened
- Phase 9: module contract validation is stricter
- Phase 11: project creation failure handling is safer
- Phase 12: terminal success/failure reporting is trustworthy
- Phase 14: section toggles feel stable
- Phase 16: module create-hook contract is unambiguous
- Phase 17: project creation input is filesystem-safe
- Phase 18: module identity is unique
- Phase 19: required module paths are validated at startup
- Phase 20: non-interactive menus do not show a misleading cursor
- Phase 21: saved-directory duplicates are normalized away
- Phase 22: Windows-invalid reserved names are blocked before filesystem mutation
- Phase 23: directory browser failure states are not misreported as empty folders
- Phase 24: module-generated starter files follow the platform encoding contract

After Phase 4, the platform should be in a reasonable state to begin `esp32` work if needed, even if Phase 5 and Phase 6 are still modest.

## Definition Of Ready For ESP32

The platform is ready for the first full `esp32` implementation when:
- modules can register and own their own actions cleanly
- module and project settings have a stable structure
- project creation supports module-specific initialization
- terminal launching is standardized enough for workflow reuse
- menu composition is strong enough to support a real module screen
- mutation flows refresh predictably without ad hoc stack surgery

## Non-Goals For This Phase

Do not do these before the platform items above are handled:
- full ESP32 upload flow
- serial monitor integration
- board-specific workflow logic in the core
- hardcoded module-specific exceptions in shared files

## Summary

The platform does not need a rewrite.

It does need one more platform pass before `esp32` becomes the first serious end-to-end module.

The purpose of this plan is to make sure `esp32` lands as a clean proof of the architecture rather than as the start of another monolith.

## Review Notes Added After Recent Hardening Pass

These items were identified during the latest review of the current `switchboard` tree and should be treated as active cleanup items before or alongside `esp32` work.

### A. Documentation Drift

Problem:
- this problem was fixed in the current pass
- `SYSTEM-OVERVIEW.md` now reflects `switchboard/` as the active project

Needed work:
- keep the overview synchronized as the codebase evolves

### B. Plan Drift

Problem:
- this file still reads like many core platform phases are open even though a large part of that work is already implemented
- that makes it harder to tell what is truly still blocking `esp32`

Needed work:
- split this file into clearly completed versus still-open work
- mark platform-hardening phases that are already reflected in code
- keep only active blockers and pending polish as open items

### C. Settings UX Is Still Minimal

Problem:
- the settings architecture exists and settings files can be initialized safely
- ESP32 now has guided module and project settings prompts
- however, most non-ESP32 settings flows still lean on opening raw JSON files in the TUI editor

Why it matters:
- `esp32` will likely depend more heavily on settings than the current placeholder modules
- board, port, baud, and related workflow options may become awkward if settings remain only raw JSON entry points

Needed work:
- decide whether other modules need guided settings flows too
- decide how far Switchboard should go toward in-app settings editing versus keeping JSON as the advanced path

### D. ESP32 Module Is Still Not End To End

Problem:
- the placeholder actions were replaced with terminal-backed PlatformIO command launch flows
- the initial live test pass now succeeded for:
  - PlatformIO detection
  - board selection
  - upload to a real ESP32
  - serial monitor launch
- the remaining gap is longer-term validation and refinement against real projects, real ports, and repeated hardware use

Why it matters:
- the platform appears structurally ready enough that the main remaining proof is real `esp32` workflow behavior

Needed work:
- validate upload and monitor behavior against real ESP32 projects
- refine the flow based on real PlatformIO usage and board or port edge cases
- decide whether additional ESP32-specific menus or guided workflows are needed after real use

### D1. ESP32 Blueprint Is Not Yet A Real PlatformIO Project Skeleton

Problem:
- the ESP32 blueprint currently only contains a README stub
- the sampled inbox PlatformIO project confirms the real project shape is centered around a root `platformio.ini` plus `src/`, `include/`, and `lib/`

Why it matters:
- Switchboard can create an ESP32 project, but it does not yet create a project that is immediately recognizable as a usable PlatformIO project
- that weakens the value of project creation and leaves too much manual bootstrapping before upload or monitor actions make sense

Needed work:
- decide what the default ESP32 blueprint should contain as a real PlatformIO starter skeleton
- at minimum define whether new ESP32 projects should include:
  - `platformio.ini`
  - `src/main.cpp`
  - `include/`
  - `lib/`
  - a project README tuned for firmware work

### D2. ESP32 Settings Model Is Still Missing PlatformIO Environment Concepts

Problem:
- the current ESP32 settings model only covers board, baud, and port
- the sampled PlatformIO project shows an explicit environment section like `[env:esp32dev]`
- current upload and monitor actions do not model PlatformIO environment selection at all

Why it matters:
- many real PlatformIO projects will have one or more named environments
- upload and monitor flows may need to target a specific environment instead of assuming a single default project layout

Needed work:
- decide whether ESP32 settings should include a PlatformIO environment name
- decide whether environment selection should be:
  - a project setting
  - inferred from `platformio.ini`
  - chosen interactively when multiple environments exist

### D3. ESP32 Actions Do Not Yet Validate `platformio.ini`

Problem:
- current upload and serial-monitor actions assume the project is ready for `pio` commands
- they do not verify that `platformio.ini` exists at the project root before launching the terminal workflow

Why it matters:
- if a created or imported project is not actually a valid PlatformIO project, the current workflow fails late inside the terminal
- that makes the TUI feel less intentional than it should

Needed work:
- add an explicit preflight check for `platformio.ini`
- decide whether missing `platformio.ini` should:
  - show a clear TUI error
  - offer to create a starter config
  - or open a setup flow

### D4. Imported Or Existing PlatformIO Projects Need A Clear Adoption Path

Problem:
- the inbox sample project is a real PlatformIO project, but it exists outside the managed `projects/esp32/` tree
- Switchboard currently has project creation, but not a clear "adopt/import this existing PlatformIO project" workflow

Why it matters:
- real ESP32 work will often start from an existing repo or older PlatformIO folder, not only from a fresh blueprint copy
- without an import/adoption path, the ESP32 module is biased toward greenfield projects only

Needed work:
- decide whether Switchboard should support importing an existing PlatformIO project into the ESP32 project list
- if yes, define how project metadata and settings files get initialized without copying the blueprint

### D5. ESP32 Validation Should Include Real Command Expectations

Problem:
- the upload action currently runs `pio run -t upload`
- the monitor action currently runs `pio device monitor --baud ...`
- these are plausible defaults, but they have not yet been validated against real project setup and real hardware use

Why it matters:
- the architecture may be ready while the actual user workflow is still missing important command details
- real validation may reveal the need for:
  - explicit environment flags
  - different monitor command composition
  - better handling of port and baud defaults
  - additional actions such as build or clean

Needed work:
- validate the current command choices against a real PlatformIO project
- record the exact command contract Switchboard should standardize on for ESP32 work

## Concrete ESP32 Implementation Plan

This section converts the PlatformIO-specific findings into an implementation sequence for the `esp32` module.

The goal is:
- make `esp32` a real PlatformIO-oriented module
- keep ESP32-specific behavior inside the module
- avoid pushing firmware-specific exceptions back into shared core files

### Target Contract

Switchboard should treat an ESP32 project as a PlatformIO project with this expected shape:
- root `platformio.ini`
- `src/`
- `include/`
- `lib/`
- project README
- Switchboard metadata under `.project/`

Switchboard should support two ESP32 project origins:
- new project created from the ESP32 blueprint
- existing PlatformIO project adopted into Switchboard later

### Settings Contract

The ESP32 settings model should become:

Module settings:
- `defaultBoard`
- `defaultBaud`
- optional `defaultEnvironment`

Project settings:
- `board`
- `baud`
- `port`
- optional `environment`

Resolution order:
- project override first
- module default second
- if still empty, infer from `platformio.ini` where possible

### Command Contract

The initial command contract should be:

Upload:
- `pio run -t upload`
- add `-e <environment>` when an environment is set or selected
- add `--upload-port <port>` when a port is set

Serial monitor:
- `pio device monitor --baud <baud>`
- add `-e <environment>` only if that proves valid for the chosen workflow
- add `--port <port>` when a port is set

Preflight before either action:
- verify project folder exists
- verify `platformio.ini` exists
- later: detect and surface available environments

### Implementation Sequence

#### Phase P1. Blueprint Skeleton

Objective:
- make new ESP32 projects start as valid PlatformIO-shaped projects

Status:
- completed in the current pass

Changes:
- add a real `platformio.ini` starter file to `modules/esp32/blueprint/`
- add `src/main.cpp`
- add starter `include/` and `lib/` README placeholders if needed
- update the ESP32 blueprint README to describe the PlatformIO-based starter

Acceptance check:
- creating a new ESP32 project produces a recognizable PlatformIO project layout

#### Phase P2. `platformio.ini` Preflight

Objective:
- fail early and clearly when an ESP32 project is not actually ready for PlatformIO workflows

Status:
- completed in the current pass

Changes:
- add an ESP32 helper like `Test-Esp32PlatformIoProject`
- use it in upload and serial-monitor actions
- show a clear TUI message when `platformio.ini` is missing

Acceptance check:
- upload and monitor actions do not fall through to a terminal-only failure when `platformio.ini` is missing

#### Phase P3. Environment Support

Objective:
- support real PlatformIO projects with explicit environments

Status:
- completed in the current pass at the platform-contract level
- schemas, settings menus, environment detection, and command wiring are now in place
- remaining refinement belongs to command validation and real-world testing

Changes:
- extend module/project settings schema with optional environment fields
- add environment items to ESP32 module/project settings menus
- add a lightweight parser for `[env:<name>]` sections in `platformio.ini`
- when only one environment exists, allow implicit use
- when multiple environments exist and no setting is present, prompt or require a setting

Acceptance check:
- ESP32 workflows can target a named PlatformIO environment intentionally

#### Phase P4. Command Refinement

Objective:
- align upload and monitor commands with actual PlatformIO usage

Status:
- completed in the current pass at the platform-contract level
- upload and monitor now:
  - fail early if `pio` is not on PATH
  - require explicit environment selection when multiple environments exist and no setting is present
  - pass environment flags when an environment is resolved
- remaining work is real validation against installed PlatformIO and hardware

Changes:
- update upload action to include environment when set
- decide whether serial monitor should use environment flags, plain port/baud flags, or both
- validate the exact command contract against the sample project and at least one real hardware workflow

Acceptance check:
- the commands launched by Switchboard match real PlatformIO expectations for the tested project

#### Phase P5. Project Adoption Flow

Objective:
- support existing PlatformIO projects instead of only greenfield blueprint copies

Status:
- completed in the current pass
- existing external PlatformIO projects can now be adopted into the ESP32 module without copying them into `projects/esp32/`

Changes:
- add an ESP32 action like `Import Existing Project`
- allow the user to point at a PlatformIO root
- initialize `.project/project.json`
- initialize `.project/project-settings.json`
- add the project under the managed ESP32 projects view without copying the blueprint

Acceptance check:
- an existing PlatformIO project can be adopted into Switchboard and immediately use ESP32 settings and workflows

#### Phase P6. ESP32 Menu Polish

Objective:
- make the ESP32 project menu feel like a real control surface instead of a generic project menu with a few extra actions

Status:
- completed in the current pass
- ESP32 now uses a module-owned root menu and a module-owned project menu layout

Changes:
- decide whether ESP32 needs a module-specific root menu or project menu factory
- group actions into:
  - build/upload
  - monitor/debug
  - settings
  - files
- optionally add future actions such as `Build Only` and `Clean`

Acceptance check:
- ESP32 project screens read as purpose-built firmware workflows, not just generic project shells

#### Phase P7. Real Validation Pass

Objective:
- confirm the module works against a real PlatformIO project and actual device workflow

Use the inbox sample project as a reference source for:
- expected layout
- real `platformio.ini` structure
- likely environment usage

Validation flow:
1. create a fresh ESP32 project from the blueprint
2. verify its PlatformIO skeleton
3. test ESP32 settings flow
4. test upload command composition
5. test serial monitor command composition
6. compare assumptions against the inbox sample project
7. if available, validate against real hardware

Acceptance check:
- the module works on a real PlatformIO project shape
- the workflow assumptions are explicit and documented

Current status:
- initial live validation passed in testing
- Switchboard successfully created a fresh ESP32 project, resolved PlatformIO, uploaded to real hardware, and opened serial monitor
- the remaining work is extended real-world validation during normal project use, not major architecture or command-contract uncertainty

### D6. Message Screens Should Not Pause The TUI Loop

Problem:
- modal message screens pause the normal TUI loop
- when that happens, live header elements like focus status and time stop updating until the message is dismissed

Why it matters:
- informational feedback is useful, but it should not make the system feel frozen
- upload, monitor, project creation, and browser actions all rely on user-facing messages

Needed work:
- prefer non-blocking in-app notifications for normal success/error feedback
- reserve blocking modal messages only for contexts where the TUI does not currently have a menu surface to return to

### Recommended Order

1. Phase P1: Blueprint Skeleton
2. Phase P2: `platformio.ini` Preflight
3. Phase P3: Environment Support
4. Phase P4: Command Refinement
5. Phase P5: Project Adoption Flow
6. Phase P6: ESP32 Menu Polish
7. Phase P7: Real Validation Pass

### Decision Boundary On Orchestrator Use

The ESP32 module should not assume the orchestrator blueprint is part of normal day-to-day firmware work.

Default ESP32 blueprint direction:
- plain PlatformIO-oriented project blueprint
- no orchestrator files by default

If multi-AI review is useful later, it should be:
- optional
- manually requested
- layered on top of the ESP32 module workflow, not baked into the default firmware blueprint

### E. Message Prompt Path Still Uses Legacy Console Input

Problem:
- `Show-Message` still uses `Read-Host` for its "Press Enter to continue" flow
- that bypasses the custom TUI input behavior and reintroduces the default console prompt and cursor style

Why it matters:
- the platform now has a custom prompt/input system and animated cursor behavior
- keeping `Read-Host` here means message screens still feel visually inconsistent
- this is the same class of problem that previously made prompts feel broken or out of place

Needed work:
- replace the `Read-Host` path in `Show-Message` with a TUI-native keypress wait or equivalent prompt flow

### F. Stale Built-In Settings Action Still Exists

Problem:
- `app/actions/app/open-settings.ps1` still only shows the settings file path
- that behavior does not match the current settings architecture and is effectively a stale legacy action path

Why it matters:
- stale actions make the codebase harder to trust
- future work could accidentally route through an obsolete path instead of the real settings flow

Needed work:
- either remove the stale action registration entirely
- or update it so it routes into the real settings experience instead of printing a path

### G. README Still Describes The Older Platform Phase

Problem:
- `switchboard/README.md` still describes the project as the older `tui_platform` phase
- it still points at `tui-platform-architecture.md` as if that older planning document were the current entry point

Why it matters:
- the root README inside the active project should not contradict the current project identity
- this is another source of confusion for future AI review passes

Needed work:
- update `README.md` so it matches the current `switchboard` project, current docs, and current scope

### H. Persisted App State Still Contains Old Workspace Paths

Problem:
- `data/app-state.json` still contains persisted menu-state keys from the older `claude_test\\tui_platform` path

Why it matters:
- this is low severity, but it means UI state is carrying stale identity across project renames
- stale persisted keys can make section-state behavior harder to reason about while testing

Needed work:
- normalize or reset stale persisted section-state keys after the rename
- make sure future menu persistence remains tied to the current project identity
