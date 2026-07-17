# Entity Schemas

Purpose: define the entity classes used in `01_knowledge` and how they are structured.

## Common Pattern

- Folder name format: `common-name__ID`
- Required subfolders: `profile`, `logs`, `docs`, `raw`, `links`
- IDs are stable; names can change.

## Entity Classes

### Asset (`A-###`)
- Examples: machines, utilities, rooms, tools, building systems.
- Machines must be created as assets under `01_knowledge/assets/` using `A-###`.

### Part (`PT-###`)
- Examples: components or assemblies within a machine.
- Store under: `01_knowledge/assets/<machine>/parts/<part-name__PT-###>/`
- Parts are versioned; do not overwrite old revisions.

### Project (`P-###`)
- Examples: AI tooling efforts, process rollouts, internal initiatives.
- Knowledge records only; working code stays in `02_projects`.

### Campaign (`C-###`)
- Examples: marketing initiatives, ad cycles, product launches.

### Customer (`CU-###`)
- Examples: active customers, prospects with ongoing history.

### Vendor (`V-###`)
- Examples: suppliers, service providers, contractors.

### Shipment (`S-###`)
- Examples: inbound/outbound shipments with traceable history.

### Department (`D-###`)
- Examples: maintenance, marketing, sales, operations.

### Procedure (`PR-###`)
- Examples: SOPs, maintenance procedures, safety steps.

### Training Module (`TR-###`)
- Examples: training packets, onboarding modules, certification refreshers.

### Shared Reference (`SL-###`)
- Examples: cross-department technical references, shared manuals, vendor literature, and general knowledge that applies to multiple assets or teams.
- Store under: `01_knowledge/shared_library/`

## Notes

- New entity classes must be added here before use.
- Keep entity names ASCII-only in folder names.
