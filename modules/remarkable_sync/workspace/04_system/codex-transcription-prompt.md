# Codex reMarkable Transcription Job

Read `04_system/transcription-jobs.json`. It contains only new or changed documents prepared by the TUI. Do not scan every old note unless it is needed for context.

For each job:
- Inspect the listed `sourcePdf` and rendered `pageImages`.
- Update the listed `noteFile` only.
- Transcribe the handwritten notes into clean Markdown.
- Preserve useful structure: headings, bullets, numbered steps, labels, part names, measurements, and dates.
- When a drawing, diagram, layout, sketch, or visual relationship is important, include a Markdown image link to the relevant page image and briefly describe what the drawing shows.
- Do not invent unreadable words. Use `[unclear]` for uncertain text and add a short note if a page needs human review.
- Keep the source metadata already present in the file.

After finishing a note:
- Add or update `## Review Notes` with uncertainty or drawing references that deserve follow-up.
- Update `.sync/transcriptions.json` for that document ID: set `status` to `completed`, keep the same `modifiedClient`, `sourcePdf`, `noteFile`, and `pageImages`, and set `completedAt` to the current time.
- Update `04_system/index/notes-index.json` and `04_system/index/note-summaries.md` if your answer materially changes note content. If that is tedious, say so at the end so the TUI can refresh the index later.