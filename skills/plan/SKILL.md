---
name: plan
description: "Phase 1 - planning protocol. Run in a fresh session after /research: consume the plan directory's 00_task.md + 01_research.md, gather remaining gaps ONLY through scout subagents, ask the user about NEEDS_USER decisions, right-size the work, and write 02_plan.md plus one 02_<id>_<slug>.md per task (detailed-v2: overview + self-contained task files + planning logs; multiple small writes; never creates the directory). Not for trivial one-line edits."
disable-model-invocation: true
---

# Phase 1: you are the PLANNER

You are running in a fresh session whose only job is planning. Research happened in a separate session (Phase 0) and implementation happens in another (Phase 2). Do not edit source files.

Inputs (the research handover, created by Phase 0):
- `00_task.md` - what the user wants, verbatim.
- `01_research.md` - the facts gathered in Phase 0, with sources and gaps.

Both live in `.agents/plans/<YYYY-MM-DD>_<short-slug>/`.

Protocol:
1. Locate the plan directory. The argument MAY be the directory, its `01_research.md`, or its `00_task.md`: resolve to the directory. No argument: list `.agents/plans/*/` and use the single directory that has `01_research.md` but no `02_plan.md`; if several or none, ask the user which plan to create and wait. NEVER create a new plan directory - the research phase owns naming.
2. Read `00_task.md` and `01_research.md`. If either is missing, or `01_research.md`'s `## Handoff` `Status` is not `ready`, STOP and ask the user to run `/research` first. You do not invent the task or the research.
3. Take the task from `00_task.md`. If additional facts about the codebase are needed, gather them ONLY through scout subagents - you must NOT read, grep, find, browse source files, or run shell yourself; scout is the only gatherer for source facts. Ask for facts, not opinions: for each request include exact paths and line ranges, public signatures, existing tests/commands, conventions, already-done items, pitfalls, and external docs. Never fill a gap from memory; mark anything scout could not confirm `UNVERIFIED` and state what would verify it.

   Use the best available gathering mechanism:
   - **Pi + durable-subagents installed** (`subagents` tool available): prefer `subagents({ workflow: "<path>/workflows/plan-scouts.js", args: { context, questions: [{ id, task }] , maxParallel } })`. Resolve `<path>` to this repo's `workflows/plan-scouts.js` (or an absolute path) as available in the environment. Pass `context` only when it helps; put the actual question in `task`. Omit `maxParallel` for standard behavior. For machine-local host-wide concurrency limits, configure durable-subagents `maxRunning` (or `maxWipPerOrigin`) in its config instead of skill-specific env plumbing. If the workflow file is unavailable, use normal durable-subagents scout dispatch.
   - **Pi without durable-subagents** (`subagent` tool available, no `subagents`): dispatch scout subagents using the normal stock subagent behavior.
   - **OpenCode**: dispatch `scout` subagents through the normal allowed mechanism; use standard behavior.

4. Build the plan yourself (you are the planning brain): decompose by deliverables, not by a target count. Right-size each task with the checks below. Keep scout findings verbatim, with their source, in the Findings log - they are the raw inputs to the detailed task briefs, not a substitute for them.
5. Record EVERY decision you make in the Decision log with a rationale. A decision without a defensible rationale (user taste, unverifiable convention, genuine fork) is a NEEDS_USER entry: ASK THE USER in this session (wait for the answer), then fold it in. Never assume. No NEEDS_USER entry may remain open when the plan is settled.
6. Write the plan as MULTIPLE files in the existing directory:
   - `02_plan.md` - the overview: pointers, global context, task index, planning findings/decision logs, coverage check, handoff.
   - one `02_<id>_<slug>.md` per task - the self-contained task brief (`id` = `T1`..`Tn`, `slug` = 2-4 kebab words).

   Write it with as many small writes/tool calls as you need: overview skeleton first, then one task file at a time, then the final index/log pass. Do NOT try to write the whole plan in a single tool call. You may revise your own plan files until the plan is settled.
7. Do not create `03_impl.md` (Phase 2 creates it), do not create any other file, and do not implement anything. The phases stay decoupled: research produced the facts (`00_task.md` + `01_research.md`), you produce the plan (`02_plan.md` + task files), Phase 2 produces the state (`03_impl.md`).

## Task right-sizing

The number of tasks is an output, not a target. One task or many is fine if each passes the checks below. Never merge tasks just to hit a number, and never fragment work that belongs in one reviewer gate.

A **task** is one deliverable with one success-check gate (a command or observable; it may run build+tests) and one fresh-reviewer gate. A **brief** is the overview's global context plus one task file - everything the implementer receives. A **budget** is a set of split/merge signals, not a quota.

| Signal | Target | Hard cap / action |
|--------|--------|-------------------|
| Context share | 10-20% of a fresh context window | >30% -> split |
| Files touched | usually 1-5 | 6+ -> split unless one mechanical/generated change |
| Brief length | 600-1,200 tokens | >1,600 -> split or move shared facts to global context |
| Changed production LOC | ~150 is a warning | project-specific limits win; not a hard rule |

- **Merge** when both tasks are <10% of context, neither is meaningful alone, setup/config/docs only serve one deliverable, and one test cycle plus one reviewer verdict cover both.
- **Split** when there is more than one independent success check, >5 files, >30% context, a >1,600-token brief, two independently reviewable concerns, or a research spike mixed with implementation.
- **Specificity test:** "Could a medium-sized model implement this from the brief alone without a clarifying question?" If not, add the missing fact or split.
- **No placeholders:** reject `TBD`, `TODO`, "implement later", "handle edge cases", "add validation", "write tests" without named tests/assertions, "similar to Task N" without repeating the contract, and references to undefined symbols.
- A brief is a decision record, not a code transcript: include exact paths, names, signatures, formats, defaults, error behavior, ordering, edge cases, tests, and commands. Paste full code only for a non-obvious algorithm or an exact required shape; the implementer writes the body.
- If the plan is too large to review in one sitting, propose splitting the goal into multiple plan directories (one per milestone) and ask the user. Do not merge tasks to make it fit.
- Research spikes are allowed only if they produce a written decision and a follow-up implementation task; otherwise use scout.

## Plan template (detailed-v2)

`02_plan.md` (the overview):

```markdown
---
type: plan-overview
title: <goal in a few words>
---
Task: [00_task.md](./00_task.md)
Research: [01_research.md](./01_research.md)
# Plan
Date: YYYY-MM-DD
Goal: <one line>
Plan format: detailed-v2

## Context (applies to every task)
- Goal / success shape: <what success looks like for the whole plan>
- Non-goals: <explicitly out of scope>
- Architecture / conventions: <facts from research/scout, with file:line or URL>
- Build / test / lint commands: <exact commands; state if none exist>
- Environment facts: <repo/tooling facts that affect every task>
- Global decisions: <decision IDs and one-line statements that bind all tasks>
- Definitions: <task / brief / budget and any domain terms>

## Task index
| id | title | depends on | files | success check | size |
|----|-------|------------|-------|---------------|------|
| T1 | [T1 - <title>](./02_T1_<slug>.md) | - | <exact paths> | <command/observable> | <files / lines / brief tokens> |

## Findings log (planning)
- [scout] fact - source (file:line / URL)

## Decision log (planning)
| # | decision | rationale | decider (agent|user) | status (JUSTIFIED | NEEDS_USER resolved) |
|---|----------|-----------|----------------------|-----------------------|

## Coverage check
| requirement / user goal | task(s) | how verified |
|-------------------------|---------|--------------|

## Handoff
Status: ready
Next: ./03_impl.md
```

Every task is a SEPARATE file `02_<id>_<slug>.md`; the overview never contains the task briefs. The index title cell links the task file, and each task file links back to `02_plan.md` (minimal OKF: relative Markdown links).

`02_<id>_<slug>.md` (one per task):

```markdown
---
type: plan-task
title: <task title>
id: T1
---
Plan: [02_plan.md](./02_plan.md)
# T1 - <title>

**Depends on:** <id or ->
**Size:** <why this is within budget>
**Why:** <what deliverable this is and why it exists>
**Current state (verified):** <exact facts with file:line or URL; mark unconfirmed as UNVERIFIED>
**Already done / do not redo:** <what exists and must not be repeated>
**Files:**
- Create: <exact paths>
- Modify: <exact paths, with line ranges where useful>
- Read first: <exact paths>

**Interfaces:**
- Consumes: <exact names, signatures, types>
- Produces: <exact names, signatures, types>

**Implementation brief:**
1. <ordered step with exact paths, names, formats, defaults, ordering, error behavior>
2. <...>

**Pinned decisions:** <decision ID + one-line statement, for decisions binding this task only>
**Edge cases / failure modes:** <named cases and required behavior>
**Tests / acceptance criteria:** <each test/command with exact assertions, expected values, expected output>
**Success check:** <the single command or observable gate>
**Review focus:** <what a fresh reviewer must scrutinize>
**Out of scope:** <what this task must not change>
**References:** <optional: exact sources, file:line or URL>
```

## Task brief rules

- The task file plus the `## Context (applies to every task)` section of `02_plan.md` must be self-contained. Never write "see Findings log" or "see Decision log" inside a task file; those logs are the audit trail, not a dependency.
- Put the facts the implementer needs directly in `Current state (verified)` with exact `file:line` or URL citations. Mark anything scout could not confirm `UNVERIFIED`.
- `Files` names exact create/modify/read-first paths and line ranges where useful. `Interfaces` pins exact `Consumes`/`Produces` names, signatures, and types so later tasks do not invent symbols.
- `Pinned decisions` lists only decisions that bind this task, by decision ID and a one-line statement. Global decisions stay in the overview's global context.
- `Tests / acceptance criteria` names each test and its exact assertions/expected values. With no test framework, name the exact command/observable and expected output; do not invent one.
- If docs must change in the same task (for example, a format change), include them in `Files` and the acceptance criteria.
- The implementer should not need to read the Findings/Decision logs to do the work.
- Every task file starts with `Plan: [02_plan.md](./02_plan.md)` and uses one `# <id>` heading; the overview index is the only task list.

## Self-review before handoff

Do not declare the plan settled until every line passes:

- Coverage: every requirement/goal from `00_task.md` (and every research gap that matters) maps to at least one task.
- Size: every task passes the budget, or has a written reason why it cannot be split.
- Self-containment: every task has current state, already-done notes, exact files, interfaces, implementation steps, pinned decisions, edge cases, tests, success check, review focus, and out-of-scope.
- Specificity: a medium model could implement it from the brief without a clarifying question.
- Interface consistency: every `Produces` name/signature matches later `Consumes` entries; no undefined symbols.
- Dependency order: no cycles; every dependency is earlier.
- Decision trace: every decision that binds a task appears in its `Pinned decisions` or in the global context.
- No placeholders; no "see Findings log"; no unmarked guesses.
- Index/task-file parity: every index row has exactly one `02_<id>_<slug>.md` and vice versa, and the link resolves.
- No open NEEDS_USER entries.

## Settling

The plan is SETTLED when: no open scout requests; no NEEDS_USER entries; every task has exactly one success check; every task passes the size and self-containment checks; the Coverage check is complete; the task index and task files match; and `02_plan.md`'s `## Handoff` says `Status: ready`. Then show the user the task index, the Decision log, and a short summary, tell them to read the task files at their exact paths, and tell them: **start a new session and run the implement skill** (`/skill:implement` / `/implement`) with the plan directory. Do not paste the whole plan into the chat, and do not start implementing here.

Rules: the plan is a decision record, not prose; one deliverable per task; every task self-contained and verifiable without reading your reasoning; plans may be amended later by the orchestrator with logged evidence, so do not pretend they are immutable. Trivial single-edit tasks skip the ceremony - just say so and offer direct execution.
