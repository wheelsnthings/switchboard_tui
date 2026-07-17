# Meeting Extraction Prompt

Turn the available meeting materials into:

1. `transcript.md` if transcript text is available.
2. `whiteboard-notes.md` for interpreted whiteboard photos.
3. `summary.md` with decisions, blockers, and context.
4. `actions.md` with action items grouped by owner.
5. updates to `02_priorities/priorities.json`, with one separate priority object for each distinct task, follow-up, repair, purchase, investigation, blocker, or whiteboard list item.

Call out missing transcription or unclear handwriting explicitly.

Do not collapse multiple unrelated tasks into one board item. The priority board is meant to reorder individual work items, so each actionable item needs its own row.
