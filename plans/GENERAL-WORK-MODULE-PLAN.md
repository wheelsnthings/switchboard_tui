# General Work Module Plan

This file records the agreed design for a new Switchboard project type for general-purpose AI-assisted work before implementation begins.

---

## Background

Switchboard currently has specialist modules for:
- `esp32`
- `webapp`
- `python` (scaffold)

What is missing is a project type for work that is not centered on one programming stack.

The purpose of this new module is to support general project work such as:
- collecting information from many source files
- extracting and organizing data from long PDFs or documents
- building a structured project knowledge base
- asking follow-up questions against curated project material later
- coordinating larger AI-assisted analysis workflows without forcing the project into a code-first shape

Example use case:
- the user has 5 long PDF files
- orchestrator mode is used to extract and verify the contents accurately
- the results are organized into project files
- later, normal mode is used to answer questions from the collected and structured material

This is not a code-framework module. It is a general work and research module.

---

## Module Name And Intent

Working module name:
- `general`

Display name:
- `General Work`

This name is broad enough to cover:
- research
- document analysis
- structured collection projects
- mixed-source information organization
- AI-assisted synthesis work

It should not imply one language, framework, or runtime.

---

## Design Goals

### 1. Not code-type-specific

This module must not assume the project is:
- a web app
- firmware
- a Python app
- a CLI tool

It should work well for projects that are mostly:
- documents
- notes
- extracted data
- reference materials
- structured summaries

### 2. Keep the same mode model that already works

The new module should use the same proven mode structure as `webapp` and the new ESP32 design:
- `basic`
- `orchestrator`

`AGENTS.md` should remain the single authority on active mode.

### 3. Make AI startup clear and practical

The project root should always contain `AGENTS.md`.

The startup instructions should tell the AI:
- this is a general work / structured knowledge project
- the active mode is declared here
- the goal is to keep material organized, traceable, and easy to reuse
- extracted data should be stored cleanly instead of left scattered across ad hoc files

### 4. Support document-heavy workflows

The module should be designed with document and source-material workflows in mind:
- PDFs
- transcripts
- notes
- copied source text
- structured summaries
- extracted datasets

The project shape should make it easy to separate:
- raw inputs
- working notes
- curated outputs
- reusable reference material

### 5. Orchestrator mode should help with accuracy

For general work projects, orchestrator mode should be especially useful for:
- multi-document extraction
- accuracy checking
- cross-source reconciliation
- staged collection and normalization
- delegating different sources or sections to different workers

The orchestrator should help produce a reliable organized knowledge base, not just route arbitrary coding tasks.

---

## Blueprint Design

### Basic mode blueprint

New projects should start in `basic` mode by default.

The basic blueprint should include a clean, general-purpose structure such as:

```text
my-general-project/
  AGENTS.md
  context.md
  conversation-context.md
  project-tools.md
  inbox/
  docs/
    notes/
    plans/
    references/
  data/
    raw/
    extracted/
    curated/
  output/
  scripts/
  README.md
```

Rationale:
- `inbox/` for newly added files that still need processing
- `docs/notes/` for working notes
- `docs/plans/` for implementation or analysis plans
- `docs/references/` for reference material and copied specifications
- `data/raw/` for unprocessed source material
- `data/extracted/` for extracted intermediate data
- `data/curated/` for cleaned structured data ready for later Q/A
- `output/` for final reports, exported summaries, or answer-ready deliverables

### Orchestrator mode blueprint

When a project is switched to orchestrator mode:
- `AGENTS.md` should be rewritten from the orchestrator template
- `orchestrator/` support files should be copied into the project on first activation

Suggested orchestrator layout:

```text
my-general-project/
  AGENTS.md
  ...
  orchestrator/
    routing-guide.md
    worker-rules.md
    dispatch/
      to-claude.bat
      to-codex.bat
      to-gemini.bat
```

Switching back to basic mode should:
- restore the basic `AGENTS.md`
- leave `orchestrator/` in place but inactive

---

## AGENTS.md Design

### Basic mode AGENTS.md

The general-work basic template should state clearly:
- Mode: `basic`
- Project type: `general work`
- This is a structured knowledge / collection project, not a specialized code framework by default
- The AI should work directly
- The AI should keep source materials, extracted data, and curated outputs organized
- If `orchestrator/` exists, it is inactive in this mode and should be ignored

The startup rules should emphasize:
- read `AGENTS.md` first
- read `conversation-context.md`
- read `context.md`
- read `project-tools.md`
- treat organization and traceability as part of the job

### Orchestrator mode AGENTS.md

The general-work orchestrator template should state clearly:
- Mode: `orchestrator`
- Project type: `general work`
- The AI is routing and coordinating work rather than doing it directly
- Multi-source extraction, verification, and reconciliation are common uses
- The orchestrator should preserve structure and traceability in all outputs

It should also include the same runtime fallback rule now used in the other orchestrator templates:
- if the current AI runtime cannot actually dispatch or use sub-agents in the session, say so clearly and use a single-agent fallback instead of pretending orchestration happened

---

## Project Workflow Intent

### Basic mode use

Basic mode is for direct work such as:
- answering questions from already-curated material
- cleaning up notes and references
- organizing extracted data
- producing summaries or reports
- performing straightforward project updates without orchestration overhead

### Orchestrator mode use

Orchestrator mode is for heavier collection and verification tasks such as:
- dividing 5 long PDFs into sections or source assignments
- extracting facts from each source
- comparing results across sources
- consolidating extracted material into a curated project knowledge base
- producing an organized output set that later basic mode sessions can query easily

The key idea is:
- orchestrator mode builds the reliable corpus
- basic mode uses the corpus later

---

## Menu And Action Design

The project menu should likely include:
- `Run AI`
- `Mode`
- `Project Settings`
- `Module Settings`
- `Open Terminal`
- `Browse Files`
- `Open In Explorer`

Potentially useful project-specific actions for later phases:
- `Open Inbox`
- `Open Raw Data`
- `Open Curated Data`
- `Create Summary Skeleton`

Initial implementation does not need all of those extra actions. The minimum viable version should match the established mode-system pattern:
- `Run AI`
- mode switching
- settings
- file access tools

---

## Settings Design

### Module settings

Module settings should likely include:
- `aiTool`

Possibly later:
- default extraction output format
- default folder targets
- preferred summary style

### Project settings

Project settings should include:
- `mode`

Possibly later:
- project focus
- source types
- output style
- preferred extraction format

The first implementation should stay lean and only add what is needed for the mode system and `Run AI`.

---

## Blueprint Content Suggestions

### context.md

The project context template should be written for collection and analysis work, not code-only work.

Suggested fields in the State section:
- `Status`
- `Last updated`
- `Current objective`
- `Sources loaded`
- `Curated outputs`
- `Pending`
- `Blockers`

### project-tools.md

This module should have project-local tools focused on organization, for example:
- inbox organizer
- source registrar
- extraction normalizer
- context appender
- structure keeper

These do not all need to be implemented as code actions immediately. The file can define the expected working conventions first.

---

## Orchestrator Support Content

The `orchestrator/` support files should be specialized for general work rather than copied verbatim from webapp or ESP32.

### routing-guide.md

It should steer work like this:
- Codex for execution and structured file work
- Claude for planning, ambiguity, reasoning, and synthesis strategy
- Gemini for large-context or multimodal document workloads

### worker-rules.md

It should instruct workers to:
- keep sources traceable
- store extracted material in the right folders
- avoid scattering intermediate files around the project root
- update context/state after meaningful work
- preserve clean organization for later question-answering sessions

---

## File And Folder Touch Points

Expected implementation areas:

- `modules/general/module.ps1`
- `modules/general/actions/register.ps1`
- `modules/general/actions/create-project.ps1`
- `modules/general/actions/project-settings.ps1`
- `modules/general/actions/settings-helpers.ps1`
- `modules/general/actions/settings-menu-actions.ps1`
- `modules/general/actions/run-ai.ps1`
- `modules/general/menus/project.ps1`
- `modules/general/menus/settings.ps1`
- `modules/general/schema/module-settings.json`
- `modules/general/schema/project-settings.json`
- `modules/general/blueprint/AGENTS.md`
- `modules/general/blueprint/agents-orchestrator.md`
- `modules/general/blueprint/context.md`
- `modules/general/blueprint/conversation-context.md`
- `modules/general/blueprint/project-tools.md`
- `modules/general/blueprint/orchestrator/`

Possibly also:
- module visibility or project type settings if the new module should be toggleable like the others

---

## Implementation Strategy

The cleanest implementation path is to treat this as a new module rather than trying to overload the existing `python` scaffold.

Reason:
- the use case is broader than Python
- the blueprint structure is substantially different
- the module identity should be clear in menus and settings
- future features for document-heavy workflows should live in their own module boundary

---

## Implementation Order

1. Create a new `general` module scaffold with manifest, actions, menus, schema, and blueprint folders.
2. Add module settings with `aiTool`.
3. Add project settings with `mode = basic`.
4. Build the basic blueprint structure for general work projects.
5. Add `AGENTS.md` basic and orchestrator templates.
6. Add general-work `orchestrator/` support files.
7. Implement create-project behavior including placeholder substitution for blueprint files.
8. Implement `Run AI` with centralized per-tool flag handling.
9. Implement mode switching and `AGENTS.md` rewriting.
10. Add project menu and settings menu integration.
11. Validate both modes on a real document-heavy project.

---

## Validation Scenarios

The first real validation should include:

1. Create a new General Work project.
2. Confirm it starts in `basic` mode.
3. Add several source documents to `inbox/` or `data/raw/`.
4. Launch `Run AI` in basic mode and confirm startup instructions are clear.
5. Switch to orchestrator mode.
6. Confirm `AGENTS.md` is replaced and `orchestrator/` files appear.
7. Use orchestrator mode on a multi-document extraction task.
8. Confirm outputs land in structured folders rather than ad hoc root files.
9. Switch back to basic mode and verify the project is easy to query and continue using.

---

## Summary

Switchboard should gain a new `general` module for structured, non-stack-specific AI work.

Its purpose is to support projects where the main job is:
- collecting source material
- extracting and organizing information
- building a reusable curated knowledge base
- asking questions against that curated material later

The module should use the same proven `basic` / `orchestrator` mode design as the other mature modules, with `AGENTS.md` as the single source of truth.

The key behavioral model is:
- orchestrator mode for accurate multi-source collection and verification
- basic mode for ongoing direct use of the organized results
