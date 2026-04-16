# Routing Guide

Read this before every dispatch. Match the request to the best AI.

---

## Codex
**Best for: autonomous execution of well-defined tasks**

Use Codex when:
- The task is clear and the main job is writing or editing code
- Implementing a feature, refactoring, or fixing a bug
- Running file operations, organizing files, or batch work
- Writing tests
- Anything you would hand to a developer with clear instructions and expect it done without back-and-forth
- The blueprint inbox organizer, initializer, or structure keeper tools

Do NOT use Codex when:
- The task is ambiguous or needs reasoning before execution
- The output requires judgment about architecture or tradeoffs

---

## Gemini
**Best for: large context or multimodal input**

Use Gemini when:
- The task requires holding an entire large codebase in context at once
- Input includes images, PDFs, screenshots, or documents alongside code
- Cross-file analysis that would require too many reads for other agents
- Processing very long reference material or specs in one pass

Do NOT use Gemini when:
- The task is execution-focused (Codex is better)
- The context fits comfortably in a normal window

---

## Claude
**Best for: planning, reasoning, and complex problem solving**

Use Claude (dispatched as a fresh process) when:
- The task involves architecture decisions or tradeoffs
- Debugging something complex that needs reasoning through
- Writing or improving AGENTS.md, routing-guide.md, or orchestrator rules
- The task scope is unclear — dispatch Claude to clarify and produce a plan, then dispatch Codex to execute
- Reviewing or critiquing work done by another agent
- The output needs careful judgment, not just execution

Note: Claude tasks are always dispatched to a fresh Claude process — the orchestrator never handles work directly.

---

## Decision flow

```
Did the user explicitly name an AI?
  YES → Use that AI. Routing guide does not apply.
  NO  ↓
Is the task clear and execution-ready?
  YES → Is the input very large or multimodal?
          YES → Gemini
          NO  → Codex
  NO  → Claude (clarify and plan first, then re-route to Codex)
```

## Tie-breakers

**Claude vs Codex** — Can you write a one-paragraph spec for the task right now without thinking hard?
- Yes → Codex
- No → Claude first to produce the spec, then Codex to execute

**Gemini vs Claude** — Are the files involved larger than ~1000 lines total, or is there a document/image involved?
- Yes → Gemini
- No → Claude

**Gemini vs Codex** — Same size check. If files are large, Gemini. If not, Codex.

**Still uncertain** → Default to Claude. Planning is cheaper than fixing a mis-executed task.

## Mixed tasks

If a task needs planning AND execution:
1. Set Status to `In Progress (Phase 1 of 2)` before dispatch.
2. Dispatch Claude to produce a clear implementation plan — output goes to `docs/plans/`.
3. After Claude finishes and Status is `Complete`, update the State section.
4. Set Status to `In Progress (Phase 2 of 2)` and dispatch Codex to execute using that plan.
5. After Codex finishes and Status is `Complete`, confirm the overall task is done.
