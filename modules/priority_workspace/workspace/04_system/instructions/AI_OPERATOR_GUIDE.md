# AI Operator Guide

This workspace captures meetings and turns them into priorities.

Before doing work:

- Read `START_HERE.md`.
- Read `04_system/schemas/PRIORITY_SCHEMA.md`.
- Inspect `00_inbox` and `01_meetings`.

Inbox rules:

- `00_inbox` is the only manual dump folder.
- `.m4a` files are meeting audio.
- `.heic` files are whiteboard photos.
- `Process Inbox` moves raw files into `01_meetings/<date>__<topic>/raw/<kind>`.
- Local transcripts are written to each meeting folder under `transcripts`.

AI rules:

- Do not invent transcript text from audio or video files.
- If an audio/video file cannot be transcribed with available tools, record that limitation in the meeting folder.
- For whiteboard photos, describe visible structure, text, arrows, grouping, and uncertainty.
- Preserve uncertainty. Use notes like `unclear`, `possible`, or `needs confirmation`.
- Separate facts from recommendations.
- Use `02_priorities/priorities.json` as the source of truth for current priority items.
- Write export-friendly tasks with clear titles, owners when known, priority, status, source meeting, and notes.
- Split every distinct action, decision follow-up, repair, delegated task, purchase, investigation, blocker, or whiteboard list item into its own priority object. Do not combine unrelated work into one board row.
