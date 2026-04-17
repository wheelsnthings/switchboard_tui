# Dependency UI Plan

## Goal

Make dependency management easier to use by showing dependencies in the same modular structure as the rest of Switchboard.

The current global dependency screen is useful for full-system maintenance, but it is too flat when the user is only trying to work on one project type.

---

## Problem

Right now dependencies are mostly presented as one shared platform concern.

That creates a few usability problems:

- users must mentally filter dependencies that do not matter for the project type they are using
- ESP32-specific requirements are mixed into a broader settings flow
- module-focused work does not have a module-focused dependency entry point
- the system does not clearly distinguish platform-wide dependencies from module-specific ones

---

## Desired Outcome

Switchboard should support both:

1. a global dependency view for full platform maintenance
2. module-specific dependency views for focused project work

This means a user working in `esp32` should be able to see only ESP32-relevant dependencies without needing to scan unrelated items.

---

## Recommended Structure

### 1. Keep the global Dependencies menu

This remains the top-level maintenance screen for:

- full platform diagnostics
- initial environment setup
- cross-module troubleshooting

This menu should continue to show all registered dependency items.

### 2. Add module-specific Dependencies entry points

Each module should have its own `Dependencies` menu entry in places such as:

- module menu under `Module Actions`
- module settings menu

Examples:

- `ESP32 Dependencies`
- `Web App Dependencies`
- `General Work Dependencies`

These menus should show only dependencies relevant to that module.

### 3. Group dependencies by category

Dependency menus should be grouped with section headers or collapsible sections.

Examples:

- `Shared Tooling`
- `ESP32 Tooling`
- `Web Tooling`
- `AI Tooling`

This keeps the screen readable even when a module has several related tools.

---

## ESP32 Example

An `ESP32 Dependencies` menu would likely include:

- `Git`
- `Python`
- `PlatformIO`
- `ESP32 platform support`

This gives the user a direct place to resolve firmware-related setup without going through unrelated web or general-work tooling.

---

## Web App Example

A `Web App Dependencies` menu might include:

- `Git`
- `Node`
- package manager requirements if needed
- AI tool launch requirements if those are treated as dependencies

---

## General Work Example

A `General Work Dependencies` menu could remain minimal at first and only include tools actually needed by that module.

This module should not inherit irrelevant dependency noise just because the platform supports other project types.

---

## Design Rules

1. Keep platform-wide dependencies distinguishable from module-specific dependencies.
2. Do not hide important setup only inside project-level settings.
3. Prefer module-level dependency entry points over project-level dependency entry points.
4. Preserve one global dependency screen for broad maintenance.
5. Follow existing Switchboard menu patterns using sections and modular ownership.

---

## Suggested Implementation Approach

### Phase 1

- keep the current global dependency screen
- add a `Dependencies` item to each module menu
- add a filtered dependency menu for each module

### Phase 2

- add category grouping inside dependency menus
- clearly label shared vs module-specific tools
- improve dependency descriptions and install guidance

### Phase 3

- optionally add module-aware dependency shortcuts inside module settings
- optionally add project-type-sensitive dependency summaries

---

## Architectural Direction

The dependency system should move toward module-aware presentation, not a single undifferentiated list.

The dependency data model can still stay centralized, but the UI should present that data through filtered module views.

That matches the core Switchboard idea:

- one platform
- multiple specialist modules
- focused tools for the context the user is actually in

---

## Recommendation

Build this as a layered system:

- global dependency screen for full maintenance
- module-specific dependency screens for daily use
- grouped dependency sections for clarity

This gives users the information they need without forcing them to scan unrelated tooling every time.
