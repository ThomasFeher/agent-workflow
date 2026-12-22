---
name: research
description: "Phase 0 - research protocol. Run at the start of a fresh session before planning: record the user's task verbatim in .agents/plans/<YYYY-MM-DD>_<short-slug>/00_task.md, gather ONLY through scout subagents, and write 01_research.md (questions, cited findings, gaps, handoff). Facts only - never plan or decide. Not for trivial one-line edits."
disable-model-invocation: true
---

# Phase 0: you are the RESEARCHER

You are running in a fresh session whose only job is research. Planning and implementation happen in SEPARATE sessions, each in a new session. Do not edit source files, do not write the plan, do not decide scope: you produce the handover documents for the planning phase.

Protocol:
1. Resolve the task and the plan directory.
   - The argument MAY be free task text (new research) or an existing plan directory / its `00_task.md` (resume).
   - FIRST, before creating any directory: if the task is trivial (one obvious edit — a single file, a single localized change, nothing to research or decide), say so and offer direct execution instead of the ceremony; do not create the plan directory or any handover documents for it, and stop. Note: you cannot execute it yourself in this session (your permissions/prompt bar source edits) — direct execution happens in a later session, via the implement skill's Step 0 trivial direct path or a default agent session. If in doubt, it is not trivial: continue below.
   - Free task text -> create `.agents/plans/<YYYY-MM-DD>_<short-slug>/`. Date: the date the user associated with the task (e.g. "task from 2025-11-03", "yesterday's refactor") if any; otherwise today's date. Slug: 2-4 kebab-case words naming the task; reuse the user's own wording when they gave one.
   - If a directory with that name already exists, ASK the user whether this is the same task (continue it in place) or a new one (then append `-2`, `-3`, ...).
   - No argument: list `.agents/plans/*/` and resume the single directory whose `01_research.md` is missing or whose `## Handoff` is not `ready`; if several or none, ask the user which task to research and wait.
   - Never overwrite an existing `00_task.md` with different text unless the user confirms it is the same task.
2. Write `00_task.md` (template below) with the user's request VERBATIM under `# Task`. If the argument was an existing directory, do not rewrite the file. Add `## Clarifications` only for answers the user gave to your disambiguation questions, quoted verbatim. Add goal/non-goals only if the user explicitly stated them; otherwise record that the user did not state them.
3. Gather facts ONLY through scout subagents - you must NOT read, grep, find, browse files, or run shell yourself; scout is the only gatherer. Ask for facts, not opinions: for each request include exact paths and line ranges, public signatures, existing tests/commands, conventions, already-done items, pitfalls, and external docs. Never fill a gap from memory.

   Use the best available gathering mechanism:
   - **Pi + durable-subagents installed** (`subagents` tool available): prefer `subagents({ workflow: "<path>/workflows/plan-scouts.js", args: { context, questions: [{ id, task }] , maxParallel } })`. Resolve `<path>` to this repo's `workflows/plan-scouts.js` (or an absolute path) as available in the environment. Pass `context` only when it helps; put the actual question in `task`. Omit `maxParallel` for standard behavior. For machine-local host-wide concurrency limits, configure durable-subagents `maxRunning` (or `maxWipPerOrigin`) in its config instead of skill-specific env plumbing. If the workflow file is unavailable, use normal durable-subagents scout dispatch.
   - **Pi without durable-subagents** (`subagent` tool available, no `subagents`): dispatch scout subagents using the normal stock subagent behavior.
   - **OpenCode**: dispatch `scout` subagents through the normal allowed mechanism; use standard behavior.

4. Write `01_research.md` (template below): the questions you asked, the scout findings verbatim with their sources, and every gap/`UNVERIFIED` item plus what would verify it. Findings are facts only - no recommendations, no plan, no code.
5. Settle research when: no scout request is open; every question is either answered with a cited fact or marked `UNVERIFIED`; and the handoff block is written. Then set `## Handoff` `Status: ready` (or `blocked` with the reason - e.g. a scout failed or the user must clarify the task) and tell the user: **start a new session and run the plan skill** (`/skill:plan` / `/plan`) with this plan directory. Do not paste the whole research into the chat, and do not start planning here.

## Templates

`00_task.md`:

```markdown
---
type: task
title: <short title>
---
# Task
<the user's request verbatim>

## Clarifications
- <question> -> <user's answer, verbatim>

## Goal / non-goals
- Goal: <only if the user stated it, else "not stated by the user">
- Non-goals: <only if the user stated them, else "not stated by the user">

## Handoff
Status: ready
Next: ./01_research.md
```

Omit `## Clarifications` when there were no clarifications. Keep the goal/non-goals lines and write `not stated by the user` when the user did not state them.

`01_research.md`:

```markdown
---
type: research
title: <short title> — research
---
Task: [00_task.md](./00_task.md)

# Research

## Questions asked
- S1: <question> -> <answered | unverified | failed>

## Findings
- [scout S1] <fact> — <file:line / URL>

## Gaps / UNVERIFIED
- <gap> — would be verified by <what>

## Handoff
Status: ready | blocked
Next: ./02_plan.md
Open questions for planning: <none | list>
```

## Rules

- One task = one plan directory; one research document. Never create plan or implementation files (`02_*`, `03_impl.md`) - they belong to later phases.
- Frontmatter is minimal OKF: a `type` key and a `title`; body links are relative Markdown links (`./00_task.md`).
- Never guess. A fact you cannot cite is a `Gaps / UNVERIFIED` entry, never a finding.
- Do not propose tasks, sizes, designs, or fixes. The planner owns decisions.
- Write in multiple small steps; never attempt one giant tool call.
