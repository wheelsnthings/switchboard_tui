# Webapp Module Plan

This file records the agreed design decisions for the webapp module before implementation begins.

---

## Background

The webapp module currently exists as scaffolding only. The manifest, schemas, and action stubs are in place but the actions are unimplemented and the blueprint folder is empty.

The goal is to make the webapp module genuinely useful by giving new projects a real project scaffold and giving the TUI practical actions for running dev workflows.

---

## Blueprint System Design

### Two modes: Basic and Orchestrator

Every webapp project has an active mode stored in its project settings.

**Basic mode** is the default. It gives the project:
- The proven original blueprint structure (AGENTS.md, context.md, conversation-context.md, inbox/, docs/, src/, assets/, scripts/, tests/, output/)
- project-tools.md with standard tools (Inbox Organizer, Structure Keeper, Context Appender, etc.)
- scripts/init-project.ps1 and scripts/sort-inbox.ps1

**Orchestrator mode** is optional and adds AI routing capability on top of an existing project. It is never the default for a new project.

### Why the orchestrator is optional

- Simple webapps should be simple to start — the orchestrator adds real overhead (briefing-temp.txt handoffs, status tracking, crash recovery, dispatch scripts)
- When working interactively with an AI like Claude Code, the user is already the orchestrator — they decide what to ask and what to build
- A project can start basic and gain orchestrator capability if it grows complex enough to need it
- This is consistent with the existing ESP32 decision: orchestrator is always opt-in, never the default

### File layout

Orchestrator files live in an `orchestrator/` subfolder inside the project, not in the root. This keeps the root clean and makes the orchestrator clearly scoped.

```
my-webapp-project/
  AGENTS.md                      <- always present, always declares the active mode
  context.md
  conversation-context.md
  project-tools.md
  inbox/
  docs/
    notes/
    plans/
    references/
  src/
  assets/
  scripts/
    init-project.ps1
    sort-inbox.ps1
  tests/
  output/
  orchestrator/                  <- present after orchestrator is added, ignored in basic mode
    routing-guide.md
    worker-rules.md
    orchestrator-prompt.txt
    dispatch/
      to-claude.bat
      to-codex.bat
      to-gemini.bat
```

### AGENTS.md is the single authority on mode

Every AI reads AGENTS.md first. This is the rule in every blueprint. So AGENTS.md always explicitly declares what mode the project is in — not through ambiguity, through a clear declaration at the top.

- In **basic mode**: AGENTS.md contains basic project agent rules and does not reference the orchestrator/ subfolder. The orchestrator files are inert — the AI was never told to read them.
- In **orchestrator mode**: AGENTS.md contains orchestrator rules and points the AI into orchestrator/ for routing-guide.md, worker-rules.md, etc.
- Switching modes rewrites AGENTS.md. The AI can never be confused because its entry point is always unambiguous.

### Switching modes from Switchboard

The active mode is stored in the project's `.project/project-settings.json`. The webapp project menu will expose a **Switch Mode** action that:
1. Updates the mode value in project settings
2. Rewrites AGENTS.md with the correct content for the new mode
3. If switching to orchestrator for the first time, copies the orchestrator files into the orchestrator/ subfolder

Switching back to basic mode restores the basic AGENTS.md. The orchestrator/ subfolder stays but the AI ignores it. No manual file management required from the user.

---

## Webapp Module Actions

The following actions need to be implemented:

### Create Project
- Copy the basic blueprint into the new project folder
- Write the initial AGENTS.md (basic mode)
- Write initial context.md with project name and empty state
- Set mode to 'basic' in project settings
- Run git init via scripts/init-project.ps1

### Dev Workflow
- Read effective settings (project-level devCommand, fall back to module-level devCommand)
- If no devCommand is configured, prompt the user to set one first
- Launch the configured command in a side terminal

### Run Tests
- Same pattern as dev — read testCommand from effective settings, launch in side terminal

### Settings Menu
- Configure devCommand, testCommand, buildCommand at project level
- Configure default packageManager and devCommand at module level

### Switch Mode (project menu action)
- Show current mode
- Offer toggle or explicit mode selection
- Rewrite AGENTS.md and update project settings accordingly

---

## Schema Updates Needed

Current `module-settings.json`:
- packageManager (already exists)
- devCommand (already exists)

Current `project-settings.json`:
- devCommand (already exists)
- testCommand (already exists)
- buildCommand (already exists)

Add to `project-settings.json`:
- mode: 'basic' or 'orchestrator'

---

## Implementation Order

1. [x] Add mode field to project-settings schema
2. [x] Write the basic blueprint files into switchboard/modules/webapp/blueprint/
3. [x] Implement create-project action (scaffold + git init)
4. [x] Implement settings helpers (load/save/effective resolution, mirroring ESP32 pattern)
5. [x] Implement settings menu actions
6. [x] Implement dev and test actions
7. [x] Implement Switch Mode action (rewrite AGENTS.md, copy orchestrator files if needed)

## Implementation Complete

All items above are done as of 2026-04-15. The webapp module is now functional end to end.

Key files:
- blueprint/ — full project scaffold (AGENTS.md, context.md, inbox, docs, src, scripts, orchestrator/)
- blueprint/agents-orchestrator.md — AGENTS.md template for orchestrator mode
- blueprint/orchestrator/ — routing-guide.md, worker-rules.md, dispatch .bat files
- actions/settings-helpers.ps1 — load/save/effective settings, string prompt helper
- actions/settings-menu-actions.ps1 — all menu navigation and setting change handlers
- actions/create-project.ps1 — placeholder substitution in context.md, initial settings save
- actions/dev.ps1, test.ps1 — launch configured commands in side terminal
- menus/settings.ps1 — module and project settings menu definitions
