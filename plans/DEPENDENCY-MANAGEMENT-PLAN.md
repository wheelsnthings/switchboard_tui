# Dependency Management Plan

This file records the agreed design direction for a dependency-management system in Switchboard before implementation begins.

The goal is to let users inspect required tools, understand what is missing, and optionally install or configure those tools from inside the TUI.

---

## Background

Switchboard now depends on an increasing set of external tools.

Examples already in use:

- `PlatformIO` for the ESP32 workflow
- `micro` for TUI file editing
- `codex`
- `claude`
- `gemini`
- `python`
- `git`

Today, missing tools are mostly handled ad hoc:

- a feature fails
- the user sees an error such as "PlatformIO CLI not found"
- the user has to infer what Switchboard expected and where it looked

This is workable for development, but it is not a good long-term user experience if Switchboard is shared with other people or moved to new machines.

---

## Decision

Switchboard should gain an explicit dependency-management system.

It should not auto-install tools during startup.

Instead, it should:

- detect dependency presence and resolved path
- show status inside the TUI
- allow explicit refresh and installation actions
- allow explicit path configuration where appropriate

This keeps startup predictable and makes dependency behavior visible rather than implicit.

---

## Design Principles

### 1. Detection comes before installation

The first requirement is a clean status and diagnostics system.

Users should be able to answer:

- what tools does Switchboard expect?
- which ones are installed?
- where were they found?
- which features depend on them?

Installation actions are secondary.

### 2. No automatic startup installs

Switchboard should not download or install tools automatically during startup.

Reason:

- installs may require network access
- installs may require elevation
- some tools are optional depending on the user's workflow
- automatic installs are surprising and can be destructive or hard to debug

### 3. Explicit path overrides remain valid

For tools such as `PlatformIO`, an explicit path setting should remain supported.

The dependency system should complement explicit-path configuration, not replace it.

### 4. Keep shared concerns shared

Dependency status and rendering should live in shared settings/runtime code.

Tool-specific installation logic should only be implemented where it is justified.

---

## Phase 1 Scope

Phase 1 should focus on:

- dependency status menu
- shared detection helpers
- clear status display
- refresh/check-again flow
- explicit-path integration where a tool already supports it

Phase 1 should not attempt to fully install every tool.

For phase 1, only one fully managed install target is required:

- `PlatformIO`

Everything else may initially be status-only or guidance-only.

---

## Initial Dependency List

Phase 1 should list these dependencies in the UI:

- `PlatformIO`
- `micro`
- `python`
- `git`
- `codex`
- `claude`
- `gemini`

Additional dependencies can be added later without redesigning the menu system.

---

## Persistence Model

Dependency status itself should not be persistently cached as authoritative state.

Reason:

- dependency presence can change outside Switchboard
- cached status becomes stale quickly

Instead:

- dependency status should be computed on demand when the menu is built
- explicit user-configured overrides should remain persisted in the appropriate settings files

For example:

- `PlatformIO` explicit executable path continues to live in ESP32 module settings

---

## UI Model

Dependency management should appear under global settings.

Recommended entry:

- `Dependencies`

That menu should list each dependency with:

- visible status indicator
- tool name
- resolved path or short missing-state note

Recommended indicator style:

- solid block = found
- faded block = missing

Example:

- `█ PlatformIO: <user-profile>\\.platformio\\penv\\Scripts\\pio.exe`
- `░ micro: not found`

Selecting a dependency should open a tool-specific dependency details menu.

---

## Dependency Details Menu

Each dependency should have a details menu with a consistent structure.

Recommended sections:

- `Status`
- `Actions`

Status rows may include:

- tool name
- resolved path
- source of resolution
- short notes about how it is used

Actions may include:

- `Check Again`
- `Install`
- `Set Explicit Path`
- `Clear Explicit Path`
- `Open Related Settings`

Not every dependency needs every action in phase 1.

---

## Detection Model

Shared detection helpers should return structured results rather than only true/false values.

Recommended fields:

- `Id`
- `Label`
- `Found`
- `ResolvedPath`
- `ResolutionSource`
- `Notes`

Possible `ResolutionSource` values:

- `explicit-setting`
- `standard-location`
- `path`
- `not-found`

This makes the UI more informative and keeps dependency logic testable.

---

## PlatformIO In Phase 1

`PlatformIO` should be the first fully integrated managed dependency.

Phase 1 behavior for PlatformIO:

- show whether it is found
- show how it was found
- surface the current explicit-path setting if present
- allow the user to set or clear the explicit path
- allow a refresh/check-again action
- optionally allow an install action if the install path is standardized

The detection logic should reuse or improve the existing ESP32 lookup logic rather than duplicating it in a separate ad hoc way.

---

## Install Action Strategy

Installation actions should be explicit and per-tool.

They should not be grouped into a single "install everything" action in phase 1.

Reason:

- different tools install through different channels
- some tools are commercial or user-authenticated
- some users may want detection only

Phase 1 recommendation:

- `PlatformIO`: managed install or guided install
- other tools: status and guidance first

---

## Install Mechanisms

Potential install mechanisms include:

- `winget`
- `pip` or `python -m pip`
- direct download guidance
- manual explicit-path entry

Phase 1 should prefer the least surprising and most supportable mechanism for each tool.

If install logic is added for a tool, the UI should also make it clear what command will be used.

---

## Error Handling

The dependency system should provide specific errors.

Examples:

- tool not found
- install command unavailable
- network-dependent install failed
- explicit path exists but is invalid

Error messages should avoid generic "not found" wording when a more specific reason is known.

---

## Shared Helper Design

Recommended shared helper responsibilities:

- detect a dependency and return structured status
- build the list of known dependencies
- format dependency rows for UI display

Possible helper names:

- `Get-KnownDependencies`
- `Get-DependencyStatus`
- `Get-AllDependencyStatuses`

If tool-specific detection is needed, that logic should be encapsulated cleanly instead of being embedded directly into menu builders.

---

## Menu Integration Plan

Phase 1 UI integration should be:

- `Main Menu`
- `Global Settings`
- `Dependencies`
- dependency details menu

This keeps the feature discoverable without cluttering the main menu directly.

---

## Initial Implementation Notes

This feature should preserve current project constraints:

- keep PowerShell files ASCII-only
- keep shared logic modular
- do not install anything automatically at startup
- avoid scattering dependency checks across unrelated menus
- preserve explicit path settings where they already exist

The dependency system should become the single obvious place to inspect and manage required tools.

---

## Finalized Decisions

The following decisions are now considered the implementation target for phase 1.

### PlatformIO install scope

Phase 1 should include actual managed installation support for `PlatformIO`, not just guided text.

Reason:

- `PlatformIO` is already a required dependency for a core Switchboard workflow
- it is the highest-friction dependency currently causing real user issues
- a dependency system without a real fix path for `PlatformIO` would still leave the main pain point unresolved

### Preferred install mechanism for PlatformIO

Phase 1 should prefer:

- `python -m pip install -U platformio`

Fallbacks may be considered later, but the initial managed install path should target the existing Python environment that Switchboard can already detect.

This also aligns with the practical requirement that `PlatformIO` needs to become available as a CLI, not just as a vague package reference.

If Python is missing, the UI should state that clearly and report that `PlatformIO` install cannot continue until Python is available.

### Direct path entry for other tools

Phase 1 should not add direct path entry for every listed dependency.

Direct explicit-path configuration remains required only where the tool already has that concept in current settings.

For phase 1, that means:

- `PlatformIO` supports explicit path configuration
- other tools remain status-first unless a later need justifies explicit path support

This keeps the first implementation small and avoids a premature settings explosion.

### Dependency details content

Dependency menus should show both:

- current status
- where the dependency is used

Reason:

- users need to know not only that something is missing, but why it matters
- this makes the dependency screen a clearer diagnostic tool for shared use

Phase 1 details menus should therefore include short usage notes such as:

- `PlatformIO`: used by ESP32 upload and serial monitor
- `micro`: used by Open In TUI file editing
- `codex`: used by Web App Run AI when selected

### Install action visibility rule

Dependency details menus should adapt to current status.

If a dependency is already detected:

- show status
- show resolved path
- show refresh/check-again actions
- show configuration actions where supported
- do not prompt installation as the primary path

If a dependency is missing:

- show the missing state clearly
- show installation or remediation actions

This keeps the dependency UI diagnostic-first and avoids offering unnecessary install prompts when the tool is already available.

### Phase 1 scope lock

Phase 1 remains limited to:

- global dependency status menu
- dependency details menus
- shared detection helpers
- refresh/check-again flow
- explicit-path integration for `PlatformIO`
- managed install action for `PlatformIO`

Do not extend phase 1 to:

- managed installation for every tool
- background install jobs at startup
- hidden auto-remediation behavior
- per-project dependency graphs

Those can be considered later after the first dependency-management workflow is in use.
