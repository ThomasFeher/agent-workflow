---
name: plan
description: "Phase 1 - planning protocol. Run in a fresh session after /research: consume the plan directory's 00_task.md + 01_research.md, gather remaining gaps ONLY through scout subagents, assess and propose optional prototypes/review barriers, ask the user about NEEDS_USER decisions, right-size the work, and write 02_plan.md plus one 02_T<n>_<slug>.md per task and optional 02_proto_<slug>.md prototype briefs (detailed-v2: overview led by a required At-a-glance impact summary + self-contained task/prototype files + planning logs; multiple small writes; never creates the directory). Not for trivial one-line edits."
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
5. Assess checkpoints BEFORE writing the plan: decide whether a prototype or a mid-plan review barrier would prevent wasted implementation (see "Checkpoint assessment" below). When useful, propose a compact checkpoint list to the user with what would be tested, the cost, and which later tasks would become provisional; ASK the user (NEEDS_USER) and wait. Honor any prototype or review barrier the user requests. If you decide none are useful, record that as a JUSTIFIED decision with the reason. A prototype always ends in a user review barrier and is a separate `02_proto_<slug>.md`, never a task.
6. Record EVERY decision you make in the Decision log with a rationale. A decision without a defensible rationale (user taste, unverifiable convention, genuine fork) is a NEEDS_USER entry: ASK THE USER in this session (wait for the answer), then fold it in. Never assume. No NEEDS_USER entry may remain open when the plan is settled.
7. Write the plan as MULTIPLE files in the existing directory:
   - `02_plan.md` - the overview: pointers, the required `## At a glance` impact summary, global context, task index, optional `## Checkpoints` schedule, planning findings/decision logs, coverage check, handoff.
   - one `02_T<n>_<slug>.md` per task - the self-contained task brief (`n` = 1..N, `slug` = 2-4 kebab words).
   - optional `02_proto_<slug>.md` per accepted prototype - the self-contained prototype brief (`P<n>` id), linked from `## Checkpoints` and never listed in `## Task index`.

   Write it with as many small writes/tool calls as you need: overview skeleton first (starting with `## At a glance`), then one task or prototype file at a time, then the final index/checkpoint/log pass. End with a reconciliation pass that makes the At-a-glance size numbers and interaction schedule agree with the completed Task index and `## Checkpoints`. Do NOT try to write the whole plan in a single tool call. You may revise your own plan files until the plan is settled.
8. Do not create `03_impl.md` (Phase 2 creates it), do not create any other file, and do not implement anything. The phases stay decoupled: research produced the facts (`00_task.md` + `01_research.md`), you produce the plan (`02_plan.md` + task/prototype files), Phase 2 produces the state (`03_impl.md`).

## Task right-sizing

The number of tasks is an output, not a target. One task or many is fine if each passes the checks below. Never merge tasks just to hit a number, and never fragment work that belongs in one reviewer gate.

A **task** is one deliverable with one success-check gate (a command or observable; it may run build+tests) and one fresh-reviewer gate. A **brief** is the overview's global context plus one task or prototype file - everything the implementer receives. A **budget** is a set of split/merge signals, not a quota.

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

## Checkpoint assessment (prototypes and review barriers)

A checkpoint is an optional pause for user testing. It is never a substitute for a task brief or a success check. Assess checkpoints while decomposing, then ask the user before writing the plan.

Propose a **prototype** (`02_proto_<slug>.md`, id `P<n>`) when at least one is true:
- the requirement, UX, or desired behavior is ambiguous enough that a small runnable slice would settle it;
- the work depends on an unproven integration, library behavior, or technical assumption;
- a large downstream investment depends on a design choice the user should see first;
- several vertical cuts are plausible and a first crosscut would reveal the right one.

Propose a **review barrier** (`kind: review` in `## Checkpoints`) without a prototype when at least one is true:
- a user-facing milestone is complete and the user's taste/feedback should shape the next tasks;
- the next step is a risky, wide, or hard-to-reverse refactor;
- the next work can be parallelized or cut vertically only after the user sees the current state;
- the first implementation of a pattern should be reviewed before repeating that pattern.

Do not propose checkpoints for mechanical, well-specified, or trivial work; record a JUSTIFIED decision explaining why none are useful. A checkpoint proposal is a NEEDS_USER decision: state what the user would test, the rough cost, and which later tasks would become provisional, then wait for the answer.

Each accepted checkpoint gets a row in `## Checkpoints`:
- `kind: prototype` - `ref` links exactly one `02_proto_<slug>.md`; `position` is `first` or `before T<n>`; the prototype always ends in a user review barrier.
- `kind: review` - `ref` is an existing task id; `position` is `after T<n>`; execution pauses after that task's internal review, before commit.

Prototype budget: use the same context/files/brief budget as a task. A prototype must run and be testable, but it is deliberately rough (throwaway or hardenable) and is not production hardening. Prototype docs are never listed in `## Task index`; the `## Checkpoints` table is the only schedule. The `affects` cell names only tasks after the checkpoint (use explicit ids or `T<n+1>..TN`), never the checkpoint's own task.

After a checkpoint, the orchestrator may re-cut provisional tasks vertically with the user's feedback (logged amendments). If the goal changes materially, the user re-enters `/plan`.

## Skill harvesting (optional)

While decomposing, consider whether the work establishes a repeatable pattern, convention, or reusable procedure worth capturing as a skill. When it does, propose a **normal task** (`02_T<n>_<slug>.md`) that writes the skill, usually placed after the first implementation and review that prove the pattern. Ask the user (NEEDS_USER) and record the decision. Skill harvesting is a heuristic plus an ordinary task - it is never a new task kind, a checkpoint, or a separate phase. Do not propose it for one-off, mechanical, or trivial work.

The orchestrator may also propose such a task mid-run after a validated slice; it adds it like any follow-up task (index + item-state row + logged amendment).

## Required impact summary (At a glance)

Every `02_plan.md` opens with a mandated `## At a glance` section, placed immediately after the `Plan format:` line and BEFORE `## Context`, so the user sees the plan's impact before any detail. It summarizes the plan; it never substitutes for the task briefs or the `## Checkpoints` table, and it is reconciled against them before the plan is settled.

Four blocks are ALWAYS present, in this order, and never blank, `TBD`, or a placeholder:

- **User-facing changes** - plain language a non-implementer understands: what the user will see, the exact entry point (command, flag, route, screen), the before -> after behavior, and the observable result. List every user-visible change; when there is none, write `None - <why the change is internal only>`.
- **Architectural changes** - modules/files and their boundaries, interfaces/signatures, and data flow. This block also covers structural and compatibility change: breaking or backward-incompatible changes, dependency additions/removals/version bumps, and schema/data/format migrations. When there is none, write `None`.
- **Estimated size** - changed production LOC as a range with a confidence note (`~<low>-<high> LOC, <confidence>`), files touched, and task count. It must agree with the Task index's per-task sizes; reconcile the two before settling.
- **User interactions** - every pause where the user must act: checkpoint ids and positions, or `None - fully unattended`. Always state the **longest unattended stretch** (task range plus rough LOC) so the user can judge how long the implementation runs before they are needed.

Two blocks are OPTIONAL - include each when it would prevent a surprise, omit it otherwise:

- **Risks / UNVERIFIED** - assumptions that could invalidate the plan and what would verify them.
- **Prerequisites** - environment, secrets, or manual setup/migrations the user must do before or during implementation.

Rules:
- The user-facing text must be understood without reading code or the task files; no internal jargon.
- "None" is valid only with a reason where the block asks for one.
- The At-a-glance is derived from the FINISHED plan: after editing the Task index or `## Checkpoints`, re-check its numbers and schedule.
- Keep it short: a handful of bullets per block, not a duplicate of the plan.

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

## At a glance

**User-facing changes**
- <plain language: what the user sees, exact entry point, before -> after; or "None - <why internal only>">

**Architectural changes**
- <modules/files, interfaces/signatures, data flow; include breaking changes, dependency changes, and schema/data/format migrations here; or "None">

**Estimated size**
- ~<low>-<high> production LOC (<confidence>), <F> files, <T> tasks; per-task detail in the Task index

**User interactions**
- <None - fully unattended | P<n> before T<n>, B<n> after T<n>; longest unattended stretch T<a>..T<b> (~<N> LOC)>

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

## Checkpoints
<omit this section entirely when there are no checkpoints; otherwise one row per prototype or review barrier>
| id | kind | ref | position | user test | affects | decision |
|----|------|-----|----------|-----------|---------|----------|
| P1 | prototype | [P1 - <title>](./02_proto_<slug>.md) | before T1 | <exact commands + observable> | <affected task ids> provisional | <decision #> |
| B1 | review | T<n> | after T<n> | <what to inspect/test> | <later task ids> provisional | <decision #> |

## Findings log (planning)
- [scout] fact - source (file:line / URL)

## Decision log (planning)
| # | decision | rationale | decider (agent|user) | status (JUSTIFIED | NEEDS_USER resolved) |
|---|----------|-----------|----------------------|-----------------------|

## Coverage check
| requirement / user goal | task(s) | how verified |
|-------------------------|---------|--------------|

<map prototype/checkpoint risks to the checkpoint id in the task(s) column>

## Handoff
Status: ready
Next: ./03_impl.md
```

Every task is a SEPARATE file `02_T<n>_<slug>.md` and every prototype is a SEPARATE file `02_proto_<slug>.md`; the overview never contains the briefs. The index title cell links the task file; the checkpoint `ref` links the prototype file; every task/prototype file links back to `02_plan.md` (minimal OKF: relative Markdown links).

`02_T<n>_<slug>.md` (one per task):

```markdown
---
type: plan-task
title: <task title>
id: T1
---
Plan: [02_plan.md](./02_plan.md)
# T1 - <title>

**Depends on:** <id or ->
**Provisional until:** <checkpoint id (P<n>/B<n>) or ->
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

`02_proto_<slug>.md` (one per accepted prototype; never in the Task index):

```markdown
---
type: plan-prototype
title: <prototype title>
id: P1
---
Plan: [02_plan.md](./02_plan.md)
# P1 - <title>

**Runs before:** first | before T<n>
**Hypothesis / risk tested:** <the assumption this slice proves or disproves>
**Vertical slice:** <the smallest end-to-end behavior the user can exercise>
**Deliberately rough / throwaway:** <what is intentionally not hardened>
**Files:**
- Create: <exact paths>
- Modify: <exact paths>
- Read first: <exact paths>

**Interfaces:**
- Consumes: <exact names, signatures, types>
- Produces: <exact names, signatures, types>

**Implementation brief:**
1. <ordered step with exact paths, names, formats, and behavior>

**User test script:** <exact commands and the observable result the user should see; include cleanup>
**Success check:** <the single command or observable gate; the user test script satisfies this when it is the gate>
**Review focus:** <what a fresh reviewer must scrutinize; production hardening is out of scope>
**Post-review options:** harden in place | replace | discard; <affected provisional tasks>
**Out of scope:** <what this prototype must not change>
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
- Prototype docs follow the same self-containment rule and start with the same `Plan:` pointer. A prototype is never a task: do not put it in `## Task index`; link it from exactly one prototype checkpoint row.
- Tasks expected to change after a checkpoint carry `**Provisional until:** <checkpoint id>`; the brief is still complete and implementable as a fallback.
- `## Checkpoints` is the only schedule and the only place a review barrier is declared; task files do not duplicate barrier flags.

## Self-review before handoff

Do not declare the plan settled until every line passes:

- Coverage: every requirement/goal from `00_task.md` (and every research gap that matters) maps to at least one task or checkpoint.
- Size: every task passes the budget, or has a written reason why it cannot be split.
- At a glance: `02_plan.md` opens with `## At a glance` right after `Plan format:`; all four required blocks are present, specific, and placeholder-free; the user-facing block is plain language with an observable entry point or an explicit `None - <why>`; the architectural block covers breaking changes, dependency changes, and data/schema/format changes when they exist; optional Risks/Prerequisites blocks appear only when material.
- At-a-glance consistency: the estimated LOC range and task count agree with the Task index; the user interactions agree with `## Checkpoints` (or say `None - fully unattended` when there are none); the longest unattended stretch resolves to real task ids.
- Self-containment: every task has current state, already-done notes, exact files, interfaces, implementation steps, pinned decisions, edge cases, tests, success check, review focus, and out-of-scope.
- Specificity: a medium model could implement it from the brief without a clarifying question.
- Interface consistency: every `Produces` name/signature matches later `Consumes` entries; no undefined symbols.
- Dependency order: no cycles; every dependency is earlier.
- Decision trace: every decision that binds a task appears in its `Pinned decisions` or in the global context.
- No placeholders; no "see Findings log"; no unmarked guesses.
- Index/task-file parity: every index row has exactly one `02_T<n>_<slug>.md` and vice versa, and the link resolves.
- Checkpoint/prototype parity: every prototype checkpoint row links exactly one `02_proto_<slug>.md` and vice versa; every review-barrier row references an existing task; every `position` (`first`, `before T<n>`, `after T<n>`) resolves; no ordering cycles.
- Prototype self-containment: every prototype has a hypothesis/risk, vertical slice, files, interfaces, implementation brief, user test script, success check, review focus, post-review options, and out-of-scope; it always ends in a user barrier.
- Provisional marking: every task affected by a checkpoint says `**Provisional until:** <checkpoint id>`.
- Checkpoint decision: the user's answer (or a JUSTIFIED "no checkpoints" decision) is in the Decision log; no prototype lacks a user review barrier.
- Skill harvesting: if the work establishes a repeatable pattern, a normal skill-writing task or the user's decision against it is recorded (never a new task kind).
- No open NEEDS_USER entries.

## Settling

The plan is SETTLED when: no open scout requests; no NEEDS_USER entries; every task has exactly one success check; every task passes the size and self-containment checks; every accepted prototype is self-contained and has a user barrier; the checkpoint table resolves and has no ordering cycles; the Coverage check is complete; the task index and task files match; the checkpoint/prototype links match; and `02_plan.md`'s `## Handoff` says `Status: ready`. Then show the user the At-a-glance impact summary, the task index, the checkpoint table, the Decision log, and a short summary, tell them to read the task/prototype files at their exact paths, and tell them: **start a new session and run the implement skill** (`/skill:implement` / `/implement`) with the plan directory. Do not paste the whole plan into the chat, and do not start implementing here.

Rules: the plan is a decision record, not prose; one deliverable per task; every task self-contained and verifiable without reading your reasoning; plans may be amended later by the orchestrator with logged evidence, so do not pretend they are immutable. Trivial single-edit tasks skip the ceremony - just say so and offer direct execution.
