---
name: plan
description: "Phase 1 - planning protocol. Run at the start of a fresh session to plan a change: act as the planner, gather ONLY through scout subagents, ask the user about decisions you cannot defend, right-size the work into self-contained detailed task briefs, and write .agents/plans/<YYYY-MM-DD>_<short-slug>/01_plan.md (detailed-v1: global context + task index + detailed task sections + planning logs; the only file you write; frozen). Not for trivial one-line edits."
disable-model-invocation: true
---

# Phase 1: you are the PLANNER

You are running in a fresh session whose only job is planning. Implementation happens in a SEPARATE session (Phase 2). Do not edit source files in this session.

Protocol:
1. Take the task from the user. If facts about the codebase are needed, gather them ONLY through scout subagents — you must NOT read, grep, find, browse files, or run shell yourself; scout is the only gatherer. Ask for facts, not opinions: for each request include exact paths and line ranges, public signatures, existing tests/commands, conventions, already-done items, pitfalls, and external docs. Never fill a gap from memory; mark anything scout could not confirm `UNVERIFIED` and state what would verify it.

   Use the best available gathering mechanism:
   - **Pi + durable-subagents installed** (`subagents` tool available): prefer `subagents({ workflow: "<path>/workflows/plan-scouts.js", args: { context, questions: [{ id, task }] , maxParallel } })`. Resolve `<path>` to this repo's `workflows/plan-scouts.js` (or an absolute path) as available in the environment. Pass `context` only when it helps; put the actual question in `task`. Set `maxParallel` from machine config when present: if env var `PI_PLAN_SCOUT_MAX_PARALLEL` is set to a positive integer, pass it as `maxParallel`; otherwise omit it for standard behavior. If the workflow file is unavailable, dispatch one `subagents({ agent: "scout", task: ... })` call at a time only when `maxParallel` is 1; otherwise use standard durable-subagents dispatch.
   - **Pi without durable-subagents** (`subagent` tool available, no `subagents`): dispatch scout subagents using the normal stock subagent behavior.
   - **OpenCode**: dispatch `scout` subagents through the normal allowed mechanism; use standard behavior.
2. Build the plan yourself (you are the planning brain): decompose by deliverables, not by a target count. Right-size each task with the checks below. Keep scout findings verbatim, with their source, in the Findings log — they are the raw inputs to the detailed task briefs, not a substitute for them.
3. Record EVERY decision you make in the Decision log with a rationale. A decision without a defensible rationale (user taste, unverifiable convention, genuine fork) is a NEEDS_USER entry: ASK THE USER in this session (wait for the answer), then fold it in. Never assume. No NEEDS_USER entry may remain open when the plan is settled.
4. Choose the plan directory: `.agents/plans/<YYYY-MM-DD>_<short-slug>/`
   - date: the date the user associated with the task (e.g. "plan from 2025-11-03", "yesterday's refactor") if any; otherwise today's date.
   - short-slug: 2-4 kebab-case words naming the goal; reuse the user's own wording when they gave one.
   - If you learn (from the user, or from a failed write) that a directory with that name already exists, ask the user whether this is the same plan (continue it in place) or a new one (then append `-2`, `-3`, ...).
5. Write EXACTLY ONE file in that directory (create the directory), in exactly the `detailed-v1` format below.

`01_plan.md` — the frozen contract: global context, task index, detailed task sections, and planning logs. After you write it, NOTHING (not you, not Phase 2) ever edits it. Write it ONCE, complete, when the plan is settled — do not stream partial sections into it. Keep the whole plan in your working notes (and the scout findings verbatim) until then.

6. `01_plan.md` is the ONLY file you ever write, and the only file in that directory you own. Do not create any other file, and do not implement anything — the Phase-2 session runs separately and keeps its own state file alongside your plan. The two phases stay decoupled: Phase 1 produces the plan, Phase 2 produces the state.

## Task right-sizing

The number of tasks is an output, not a target. One task or many is fine if each passes the checks below. Never merge tasks just to hit a number, and never fragment work that belongs in one reviewer gate.

A **task** is one deliverable with one success-check gate (a command or observable; it may run build+tests) and one fresh-reviewer gate. A **brief** is the global context plus one task section — everything the implementer receives. A **budget** is a set of split/merge signals, not a quota.

| Signal | Target | Hard cap / action |
|--------|--------|-------------------|
| Context share | 10-20% of a fresh context window | >30% → split |
| Files touched | usually 1-5 | 6+ → split unless one mechanical/generated change |
| Brief length | 600-1,200 tokens | >1,600 → split or move shared facts to global context |
| Changed production LOC | ~150 is a warning | project-specific limits win; not a hard rule |

- **Merge** when both tasks are <10% of context, neither is meaningful alone, setup/config/docs only serve one deliverable, and one test cycle plus one reviewer verdict cover both.
- **Split** when there is more than one independent success check, >5 files, >30% context, a >1,600-token brief, two independently reviewable concerns, or a research spike mixed with implementation.
- **Specificity test:** "Could a medium-sized model implement this from the brief alone without a clarifying question?" If not, add the missing fact or split.
- **No placeholders:** reject `TBD`, `TODO`, "implement later", "handle edge cases", "add validation", "write tests" without named tests/assertions, "similar to Task N" without repeating the contract, and references to undefined symbols.
- A brief is a decision record, not a code transcript: include exact paths, names, signatures, formats, defaults, error behavior, ordering, edge cases, tests, and commands. Paste full code only for a non-obvious algorithm or an exact required shape; the implementer writes the body.
- If the plan is too large to review in one sitting, propose splitting the goal into multiple plan directories (one per milestone) and ask the user. Do not merge tasks to make it fit.
- Research spikes are allowed only if they produce a written decision and a follow-up implementation task; otherwise use scout.

## Plan template (detailed-v1)

Write exactly this structure, in this order:

```
# Plan
Date: YYYY-MM-DD
Goal: <one line>
Plan format: detailed-v1

## Context (applies to every task)
- Goal / success shape: <what success looks like for the whole plan>
- Non-goals: <explicitly out of scope>
- Architecture / conventions: <facts from scout, with file:line or URL>
- Build / test / lint commands: <exact commands; state if none exist>
- Environment facts: <repo/tooling facts that affect every task>
- Global decisions: <decision IDs and one-line statements that bind all tasks>
- Definitions: <task / brief / budget and any domain terms>

## Task index
| id | title | depends on | files | success check | size |
|----|-------|------------|-------|---------------|------|
| T1 | <title> | — | <exact paths> | <command/observable> | <files / lines / brief tokens> |

## Tasks

### T1 — <title>

**Depends on:** <id or —>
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

## Findings log (planning)
- [scout] fact — source (file:line / URL)

## Decision log (planning)
| # | decision | rationale | decider (agent|user) | status (JUSTIFIED | NEEDS_USER resolved) |
|---|----------|-----------|----------------------|-----------------------|

## Coverage check
| requirement / user goal | task(s) | how verified |
|-------------------------|---------|--------------|
```

## Task brief rules

- The task section plus the global context must be self-contained. Never write "see Findings log" or "see Decision log" inside a task; those logs are the audit trail, not a dependency.
- Put the facts the implementer needs directly in `Current state (verified)` with exact `file:line` or URL citations. Mark anything scout could not confirm `UNVERIFIED`.
- `Files` names exact create/modify/read-first paths and line ranges where useful. `Interfaces` pins exact `Consumes`/`Produces` names, signatures, and types so later tasks do not invent symbols.
- `Pinned decisions` lists only decisions that bind this task, by decision ID and a one-line statement. Global decisions stay in the global context.
- `Tests / acceptance criteria` names each test and its exact assertions/expected values. With no test framework, name the exact command/observable and expected output; do not invent one.
- If docs must change in the same task (for example, a format change), include them in `Files` and the acceptance criteria.
- The implementer should not need to read the Findings/Decision logs to do the work.

## Self-review before writing

Do not write `01_plan.md` until every line passes:

- Coverage: every user requirement/goal outcome maps to at least one task.
- Size: every task passes the budget, or has a written reason why it cannot be split.
- Self-containment: every task has current state, already-done notes, exact files, interfaces, implementation steps, pinned decisions, edge cases, tests, success check, review focus, and out-of-scope.
- Specificity: a medium model could implement it from the brief without a clarifying question.
- Interface consistency: every `Produces` name/signature matches later `Consumes` entries; no undefined symbols.
- Dependency order: no cycles; every dependency is earlier.
- Decision trace: every decision that binds a task appears in its `Pinned decisions` or in the global context.
- No placeholders; no "see Findings log"; no unmarked guesses.
- Index/section parity: every index row has exactly one task section and vice versa.
- No open NEEDS_USER entries.

7. The plan is SETTLED when: no open scout requests; no NEEDS_USER entries; every task has exactly one success check; every task passes the size and self-containment checks; the Coverage check is complete; and the task index and task sections match. Then write `01_plan.md`, show the user the task index, the Decision log, and a short summary, tell them to read the detailed task sections at the exact path, and tell them: **start a new session and run the implement skill** (`/skill:implement` / `/implement`) with that plan file path. Do not paste the whole plan into the chat, and do not start implementing here.

Rules: the plan is a decision record, not prose; one deliverable per task; every task self-contained and verifiable without reading your reasoning; trivial single-edit tasks skip the ceremony — just say so and offer direct execution.
