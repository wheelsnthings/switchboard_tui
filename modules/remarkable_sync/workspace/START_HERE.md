# reMarkable Sync

This workspace mirrors files exported from the reMarkable tablet.

- `mirror/` is the local folder structure that should match the tablet.
- `.sync/manifest.json` stores reMarkable document IDs, paths, and modified timestamps.
- `archive/` receives old local exports when a tablet document is moved, renamed, or removed.
- `logs/sync.log` records each sync run.

The first workflow is intentionally tablet-to-computer. Treat files in `mirror/` as exports from the tablet, not the editable source of truth.

Tablet folders named `local` are ignored by default and are not mirrored or transcribed. Change `ignoredFolderNames` in `data/module-settings/remarkable_sync.json` if you want a different ignored folder name.

Scaling notes:
- The TUI tracks prepared/completed transcription state in `.sync/transcriptions.json`.
- Unchanged documents with current note files are skipped instead of being sent back to Codex.
- `04_system/index/notes-index.json` and `04_system/index/note-summaries.md` let Codex answer questions by searching an index first instead of reading every note.
