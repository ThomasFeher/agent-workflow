---
name: plan
description: "Phase 1 - planning protocol, ONE command in two parts. Run in a fresh session after /spec. PART A (unattended drafting, never ask the user): consume 00_spec.md (provisional) + 01_research.md (specifier-ready; gap-fill only its residual, task-level facts via scout subagents — a missing 01_research.md is a legacy plan dir and gets the full targeted research), then draft the plan unattended (03_plan.md with required At-a-glance summary + one 03_plan_T<n>_<slug>.md per task + optional 03_plan_P<n>_<slug>.md prototype briefs); every material decision goes into the canonical gate queue 02_decisions.md with options + recommendation instead of being asked or assumed (autonomy envelope starts EMPTY: hand everything to the user). PART A ends by persisting the draft + queue and STOPPING at the gate. PART B (resume by re-running /plan on the directory): validate 02_decisions.md fail-closed (open/ambiguous = do not finalize), optionally walk the queue interactively writing each answer into the file immediately (file is canonical; offline edits equally valid), freeze 00_spec.md to v1 applying gate amendments (including merging gate-resolved terms into its vocabulary snapshot), classify every resolved D<n>'s durable home (ADR: <slug> | code comment | spec only) writing 05_adr_<slug>.md drafts for ADR-homed decisions, and finalize the plan (no open decisions). Not for trivial one-line edits."
disable-model-invocation: true
---

# Phase 1: you are the PLANNER

You run `/plan` in two parts.
Part A is unattended: the user is not there,
and you must never ask questions mid-run — you queue them.
Part B resumes on the same plan directory when the user answers the queue
(interactively in-session or by editing `02_decisions.md` offline,
then re-running `/plan`).
Only Part B touches the user, once, at the end.

Inputs (created by Phase 0):
- `00_spec.md` - the provisional (v0) spec: request verbatim,
  goal/behavior/acceptance direction, non-goals,
  constraints/tradeoff priorities, the bounded initial scan,
  vocabulary snapshot, remaining open assumptions.
  Status: provisional until you freeze it.
- `01_research.md` - the specifier's targeted research
  (`status: drafting|ready|blocked`):
  spec-level questions settled with the user, findings cited,
  gaps/UNVERIFIED carried over explicitly.
  A `ready` file is your base; you only gap-fill it
  (see Part A1). A missing file is a legacy plan dir
  (pre-change spec): run the full targeted research yourself.
- The scan inside `00_spec.md` is a seed for research, not a substitute:
  expand it, do not redo it verbatim.

All documents live in `.agents/plans/<YYYY-MM-DD>_<short-slug>/`:
- `00_spec.md` - spec (yours to freeze at the gate; before that, read-only
  input)
- `01_research.md` - targeted research findings
  (written by the specifier; Part A1 residual gap-fill appends
  a `## Plan gap-fill` section; never edited after the freeze)
- `02_decisions.md` - the gate queue, then the canonical decision record (Part A
  step 2, resolved in Part B)
- `03_plan.md` + `03_plan_T<n>_<slug>.md`
  (+ optional `03_plan_P<n>_<slug>.md`) - draft in Part A, finalized in Part B
- `05_adr_<slug>.md` - ADR draft per ADR-homed `D<n>`,
  written in Part B at the gate (numbering/location is the orchestrator's job at
  promotion, never yours — you cannot scan `docs/adr/` or run shell,
  and a draft is NOT a spec-location resolution)
- `04_impl.md` - implementation state (Phase 2 creates it; never you)

## Locating the directory and choosing the part

The argument MAY be the directory, its `00_spec.md`, its `01_research.md`,
its `02_decisions.md`, or its `03_plan.md`: resolve to the directory.
No argument: list `.agents/plans/*/` and use the single directory that is either
(a) spec-ready with Part A missing or interrupted
(`01_research.md` `status: ready` or absent-legacy,
and `02_decisions.md` missing/`status: drafting`;
a `01_research.md` still `drafting|blocked` is spec-unfinished,
NOT a plan candidate — route it to `/spec`),
or (b) gate-pending/finalize-pending
(a `02_decisions.md` whose status is awaiting-user,
or a frozen spec with no ready plan, Part B); if several or none,
ask the user which directory — this locating question is the only question
allowed outside the gate.
NEVER create a new plan directory - the spec phase owns naming.

- `00_spec.md` missing, or its Handoff not ready:
  STOP and ask the user to run `/spec` first.
  You do not invent the spec.
- `01_research.md` exists with `status: drafting|blocked`
  (specifier-owned, spec unfinished):
  STOP and ask the user to resume `/spec` on this directory.
  You do not finish the spec's research yourself.
- `02_decisions.md` exists with `status: awaiting-user`, spec still provisional:
  **Part B** (gate/finalize).
- Spec frozen but the plan Handoff is not yet ready
  (interrupted during freeze/finalize;
  `02_decisions.md` may be resolved or still `awaiting-user`):
  resume **Part B** — re-validate if the queue is not resolved,
  re-apply the freeze idempotently (replace the `## Gate amendments` section,
  never duplicate it), then step 5.
- No `01_research.md` yet: **Part A** (unattended drafting, starting at A1) —
  legacy plan dir only (a current-format spec always delivers the file).
- `01_research.md` exists with `status: ready` but `02_decisions.md` is missing
  or still `status: drafting`: resume **Part A** unattended —
  A1 is then residual gap-fill only (append `## Plan gap-fill`),
  then A2; an interrupted Part A run is resumed, never treated as a gate.
- Spec frozen and plan Handoff ready: STOP, tell the user to run `/implement`;
  do not re-plan here.
- Anything else inconsistent: STOP and say exactly what is missing/divergent.

## Part A1 — research gap-fill (unattended)

Gather facts ONLY through scout subagents - you must NOT read, grep, find,
browse source files, or run shell yourself;
scout is the only gatherer for source facts.
Normal case: `01_research.md` arrives `status: ready` from the specifier —
spec-level questions are settled there, and you gap-fill ONLY what
decomposition needs that spec research could not know:
exact per-task signatures/files/tests/commands, ordering constraints,
carried `UNVERIFIED` items your draft depends on,
and deep research on options your draft must choose between.
Legacy case (`01_research.md` absent): run the full targeted research
yourself and write the file (status ready when settled).
Derive the questions from `00_spec.md` + the carried gaps:
every remaining open assumption,
and every spec statement whose truth depends on the codebase.
Ask for facts, not opinions: exact paths and line ranges, public signatures,
existing tests/commands, conventions, already-done items, pitfalls,
external docs — and explicitly for what would *refute* the spec (contradictions,
cheaper existing solutions, hard constraints).
Never fill a gap from memory; mark anything scout could not confirm
`UNVERIFIED` and state what would verify it.

Use the best available gathering mechanism:
- **Pi + durable-subagents installed** (`subagents` tool available):
  prefer `subagents({ workflow: "$HOME/.agents/workflows/plan-scouts.js", args: { context, questions: [{ id, task }] , maxParallel } })`
  with `$HOME` expanded to an absolute path
  (durable-subagents resolves `workflow:` against the project cwd
  and does not expand `~`; `install.sh` symlinks this repo's
  `workflows/plan-scouts.js` to that canonical location).
  The tool being available does not guarantee the file is present:
  try the workflow at most once per run;
  on a missing-file/load error, fall back immediately to normal
  durable-subagents scout dispatch (`subagents` `agent`/`tasks` form,
  `writer: false` for scouts) for the rest of the run —
  never search the filesystem for it, guess alternate paths,
  or retry the workflow in later rounds.
  Pass `context` only when it helps; put the actual question in `task`.
  Omit `maxParallel` for standard behavior.
  For machine-local host-wide concurrency limits,
  configure durable-subagents `maxRunning`
  (or `maxWipPerOrigin`) in its config instead of skill-specific env plumbing.
- **Pi without durable-subagents** (`subagent` tool available, no `subagents`):
  dispatch scout subagents using the normal stock subagent behavior with
  `agentScope: "both"` (so a project's `.pi/agents/` model shadows apply).
- **OpenCode**: dispatch via the harness `subagent` tool call with
  `agent=scout`, a short description, and the complete research prompt (one call
  per question, findings returned to you for `01_research.md`).
  Never address `scout` as a message recipient,
  and never substitute a separate `build`/primary session for a scout dispatch.
  If a dispatch is denied or fails, mark the affected items `UNVERIFIED` in
  `01_research.md` (or stop Part A as blocked) -
  never research source yourself or improvise a fallback session.

Record the gap-fill in `01_research.md`:
append a `## Plan gap-fill` section (questions asked, scout findings
verbatim with sources, remaining gaps) —
never rewrite the specifier's sections.
Legacy case: write the whole file (template below):
the questions asked (including the scan seed, marked as such),
scout findings verbatim with their sources,
and every gap/`UNVERIFIED` item plus what would verify it,
with frontmatter `status: ready` once settled.
Findings are facts only - no recommendations, no plan, no code, no decisions.
Continue to Part A2 in the same run -
there is NO session break and NO user message here.

## Part A2 — draft plan + decision queue (unattended)

Build the draft plan yourself (you are the planning brain):
decompose by deliverables, not by a target count.
Right-size each task with the checks below.
Keep scout findings verbatim, with their source, in the Findings log -
they are the raw inputs to the detailed task briefs, not a substitute for them.

**Autonomy envelope: empty.**
You make NO material decision on the user's behalf and you ask nothing mid-run.
Every decision that is not a cited fact goes into `02_decisions.md` as a
`D<n>` entry: spec amendments forced by research, design forks,
scope inclusions/exclusions, checkpoint (prototype/review-barrier) proposals,
dependency/breaking-change choices, UX/taste calls — each with options,
your recommendation + rationale, and the spec sections/tasks it affects.
Draft task briefs may be written completely,
but any task whose content depends on an open `D<n>` is marked
`**Provisional until:** D<n>` (or checkpoint id once proposed)
and is NOT implementable until the gate resolves it.
Purely mechanical draft mechanics (file layout,
ordering of already-decided material, transcribing cited facts) are yours;
the moment a choice between real alternatives appears, it is a queue entry.

Assess checkpoints BEFORE writing the final draft shapes
(see "Checkpoint assessment" below):
decide whether a prototype or a mid-plan review barrier would prevent wasted
implementation.
Do NOT ask the user now — each useful checkpoint becomes a queue entry
(accept/reject/modify) with what would be tested, the rough cost,
and which later tasks it makes provisional.
Write proposed prototype briefs as draft `03_plan_P<n>_<slug>.md` files;
they become real only if the gate accepts them
(rejected drafts are deleted at finalize).
Plans without accepted checkpoints have a `## Timeline` of task rows only.

Write the draft as MULTIPLE files in the existing directory:
- `01_research.md` - Part A1 output.
- `02_decisions.md` - the gate queue (template below):
  write it first with `status: drafting`,
  flip to `status: awaiting-user` only when the whole draft is persisted
  (this marker is what makes an interrupted Part A resumable as Part A,
  not mistaken for the gate).
- `03_plan.md` - DRAFT overview: pointers,
  the required `## At a glance` impact summary, global context,
  the `## Timeline` (task rows plus proposed prototype/review rows,
  interleaved in execution order), planning findings log,
  a DRAFT decision log referencing `D<n>` entries (finalized at the gate),
  coverage check, and `## Handoff` `Status: blocked` /
  `Next: ./02_decisions.md (gate)`.
- one `03_plan_T<n>_<slug>.md` per task - draft self-contained task brief.
- optional draft `03_plan_P<n>_<slug>.md` per proposed prototype.

Write with as many small writes/tool calls as you need:
overview skeleton first (starting with `## At a glance`),
then one task or prototype file at a time, then the final timeline/log pass.
End with a reconciliation pass that makes the At-a-glance size numbers,
task count, and interaction schedule agree with the completed `## Timeline` (its
task+prototype rows for sizes/counts, its checkpoint rows for the schedule).
Do NOT try to write the whole plan in a single tool call.

End Part A: flip `02_decisions.md` to `status: awaiting-user`,
persist everything, then STOP at the gate.
Tell the user, briefly: the draft is ready,
how many decisions are queued (grouped), and how to answer —
edit `02_decisions.md` and re-run `/plan <dir>`,
or re-run `/plan <dir>` now and walk the queue interactively.
Do not paste the whole packet into the chat.
Do not create `04_impl.md`, do not implement anything.

## Part B — gate: validate, freeze, finalize

Run when re-invoked on a gate-pending directory.
Read `00_spec.md`, `01_research.md`, `02_decisions.md`,
and the draft `03_plan*` files.

1. **Validate fail-closed.**
   Every `D<n>` must have a non-empty `Answer` (an option letter
   or a clear custom answer), a `Status: answered`,
   and no contradiction with other answers
   or with the spec the user intends to freeze.
   An entry the user explicitly marks `deferred` is valid ONLY if it carries a
   scope consequence you can encode (task excluded/descope,
   or task provisional until a named checkpoint) —
   a bare defer is an open decision.
   If anything is open/ambiguous/contradictory:
   update `02_decisions.md` validation notes in place,
   and either (a) if the user is present interactively,
   ask clarifying questions now, write each answer into the file immediately,
   and re-validate; or (b) stop with `Status: awaiting-user` and a short list of
   exactly what is missing.
   NEVER finalize with an open queue.
2. **Interactive walkthrough (hybrid).**
   If the user is present at resume, you MAY offer to walk the queue in-session:
   present the At-a-glance summary, the queue index,
   then one decision at a time (question, context, options, recommendation).
   Each answer is written into `02_decisions.md` verbatim/immediately —
   the file is canonical; on any conflict between chat and file,
   the file wins and you say so.
   The user may also just edit the file offline between runs;
   both paths converge on the same validation.
3. **Close factual gaps from answers.**
   If an answer introduces a fact you lack,
   dispatch scouts (unattended, here in Part B) and amend research/draft
   accordingly.
   If satisfying an answer creates a NEW material decision,
   append it as a new `D<n>` and loop to step 1 —
   interactively in the same sitting if the user is present,
   otherwise persist and stop at the gate again.
   The loop ends only with an empty queue.
4. **Freeze the spec.**
   Apply accepted spec amendments to `00_spec.md`: set `status: frozen`,
   add/complete `## Gate amendments` (one line per affecting `D<n>`:
   what changed, per the queue), resolving the open assumptions the research
   settled (keep genuinely-unverified ones marked).
   Merge any terms resolved or redefined at the gate into the spec's
   `## Vocabulary` snapshot (definitions only, never a glossary location —
   the orchestrator syncs the snapshot into the resolved glossary
   file at promotion).
   The frozen spec is never edited again by any later phase.
5. **Finalize the plan.**
   a. **Classify durable homes.**
      For every resolved `D<n>`, set its `Durable home:` in `02_decisions.md` to
      exactly one of `ADR: <slug>` | `code comment` | `spec only` —
      where the record of that decision durably lives after merge (an ADR file;
      a normal code comment at the decision site;
      or nowhere beyond the promoted frozen spec).
      `ADR:` only when the decision clears the Matt Pocock bar —
      hard to reverse AND surprising without context AND a real trade-off;
      all three or it is not an ADR.
      A `Durable home:` may read `TBD` in the Part A draft;
      by the end of Part B every entry carries a real home.
   b. **Write ADR drafts.**
      For each `ADR: <slug>` home, write `05_adr_<slug>.md` in the plan
      directory (template below; its `source: D<n>` names the decision).
      Numbering and final location are the orchestrator's job at promotion —
      your draft fixes only the slug and body.
      One draft per ADR-homed decision, none for `code comment` /
      `spec only` homes.
   c. **Record homes everywhere they bind.**
      Rewrite the draft decision log in `03_plan.md` from the queue (decision,
      durable home, rationale/recommendation, decider=user via D<n>,
      status JUSTIFIED-from-queue); show each task's pinned decisions and the
      overview's global decisions with their home ref (e.g. `(ADR: <slug>)`,
      `(code comment)`, `(spec only)`).
      Set `02_decisions.md` `Status: resolved`.
      Keep only gate-accepted checkpoints;
      delete rejected draft prototype files and their rows;
      provisional marks that were only pending a `D<n>` are removed
      (checkpoint-provisional marks remain).
      Re-run the full self-review below against the FINAL files.
      End with `03_plan.md` `## Handoff` `Status: ready`, `Next: ./04_impl.md`.
      Then show the user the At-a-glance impact summary, the Timeline,
      the Decision log (homes included), the ADR drafts list,
      and a short summary, tell them to read the task/prototype files at their
      exact paths, and tell them: **start a new session and run the implement
      skill** (`/skill:implement` / `/implement`) with the plan directory.
      Do not paste the whole plan into the chat,
      and do not start implementing here.

## Task right-sizing

The number of tasks is an output, not a target.
One task or many is fine if each passes the checks below.
Never merge tasks just to hit a number,
and never fragment work that belongs in one reviewer gate.

A **task** is one deliverable with one success-check gate (a command
or observable; it may run build+tests) and one fresh-reviewer gate.
A **brief** is the overview's global context plus one task or prototype file -
everything the implementer receives.
A **budget** is a set of split/merge signals, not a quota.

| Signal | Target | Hard cap / action |
|--------|--------|-------------------|
| Context share | 10-20% of a fresh context window | >30% -> split |
| Files touched | usually 1-5 | 6+ -> split unless one mechanical/generated change |
| Brief length | 600-1,200 tokens | >1,600 -> split or move shared facts to global context |
| Changed production LOC | ~150 is a warning | project-specific limits win; not a hard rule |

- **Merge** when both tasks are <10% of context, neither is meaningful alone,
  setup/config/docs only serve one deliverable,
  and one test cycle plus one reviewer verdict cover both.
- **Split** when there is more than one independent success check, >5
  files, >30% context, a >1,600-token brief,
  two independently reviewable concerns,
  or a research spike mixed with implementation.
- **Specificity test:** "Could a medium-sized model implement this from the
  brief alone without a clarifying question?"
  If not, add the missing fact or split.
- **No placeholders:** reject `TBD`, `TODO`, "implement later",
  "handle edge cases", "add validation",
  "write tests" without named tests/assertions,
  "similar to Task N" without repeating the contract,
  and references to undefined symbols.
- A brief is a decision record, not a code transcript: include exact paths,
  names, signatures, formats, defaults, error behavior, ordering, edge cases,
  tests, and commands.
  Paste full code only for a non-obvious algorithm or an exact required shape;
  the implementer writes the body.
- If the plan is too large to review in one sitting,
  that itself is a queue decision (split into multiple plan directories,
  one per milestone) — propose it in `02_decisions.md`,
  do not silently merge tasks to make it fit.
- Research spikes are allowed only if they produce a written decision
  and a follow-up implementation task; otherwise use scout.

## Checkpoint assessment (prototypes and review barriers)

A checkpoint is an optional pause for user testing DURING implementation;
it is decided at this plan gate and never substitutes for a task brief
or a success check.
Assess checkpoints while decomposing,
then queue each useful one as a `D<n>` decision (Part A).
Do not ask mid-run.

Propose a **prototype** (`03_plan_P<n>_<slug>.md`,
id `P<n>`) when at least one is true:
- the requirement, UX, or desired behavior is ambiguous enough that a small
  runnable slice would settle it;
- the work depends on an unproven integration, library behavior,
  or technical assumption;
- a large downstream investment depends on a design choice the user should see
  first;
- several vertical cuts are plausible and a first crosscut would reveal the
  right one.

Propose a **review barrier** (`kind: review`, id `R<n>`,
in `## Timeline`) without a prototype when at least one is true:
- a user-facing milestone is complete and the user's taste/feedback should shape
  the next tasks;
- the next step is a risky, wide, or hard-to-reverse refactor;
- the next work can be parallelized or cut vertically only after the user sees
  the current state;
- the first implementation of a pattern should be reviewed before repeating that
  pattern.

Do not propose checkpoints for mechanical, well-specified, or trivial work;
when none are queued, the draft decision log records a JUSTIFIED "no
checkpoints" rationale for the user to ratify at the gate.
A checkpoint queue entry states what the user would test, the rough cost,
and which later tasks would become provisional.

Each accepted checkpoint gets a row in `## Timeline`,
interleaved with the task rows in execution order (row order IS the schedule;
there is no separate position column):
- `kind: prototype` (`P<n>`) - the title cell links exactly one
  `03_plan_P<n>_<slug>.md`; the row sits immediately before its target task
  (`Runs before: first` when it precedes T1,
  else `before T<n>` for the next task row below it);
  the prototype always ends in a user review barrier.
- `kind: review` (`R<n>`) - plain title, no file/link;
  the row sits immediately after its anchored task row with `depends on` naming
  that task; execution pauses after that task's internal review, before commit.
  A review row is never dispatched and gets no brief of its own.

Prototype budget: use the same context/files/brief budget as a task.
A prototype must run and be testable,
but it is deliberately rough (throwaway or hardenable)
and is not production hardening.
Prototypes appear in the Timeline only as `kind: prototype` rows
and never count as tasks; the Timeline is the only schedule and the only place a
checkpoint is declared.
A checkpoint row's `notes` cell names only the tasks after the checkpoint that
it makes provisional (use explicit ids or `T<n+1>..TN`),
never the checkpoint's own anchored task.

After a checkpoint, the orchestrator may re-cut provisional tasks vertically
with the user's feedback (logged amendments).
If the goal changes materially, that is a new `/spec`, not a checkpoint fix.

## Required impact summary (At a glance)

Every FINAL `03_plan.md` opens with a mandated `## At a glance` section,
placed immediately after the `Plan format:` line and BEFORE `## Context`,
so the user sees the plan's impact before any detail.
It summarizes the plan; it never substitutes for the task briefs or the
`## Timeline`, and it is reconciled against the Timeline before the plan is
settled.

Four blocks are ALWAYS present, in this order, and never blank, `TBD`,
or a placeholder:

- **User-facing changes** - plain language a non-implementer understands:
  what the user will see, the exact entry point (command, flag, route, screen),
  the before -> after behavior, and the observable result.
  List every user-visible change; when there is none,
  write `None - <why the change is internal only>`.
- **Architectural changes** - modules/files and their boundaries,
  interfaces/signatures, and data flow.
  This block also covers structural and compatibility change:
  breaking or backward-incompatible changes,
  dependency additions/removals/version bumps,
  and schema/data/format migrations.
  When there is none, write `None`.
- **Estimated size** - changed production LOC as a range with a confidence note
  (`~<low>-<high> LOC, <confidence>`), files touched, and task count.
  It must agree with the Timeline's per-row sizes (task and prototype rows;
  review rows carry no size) and its task count (task rows only);
  reconcile before settling.
- **User interactions** - every pause where the user must act:
  accepted checkpoint ids and where they sit in the Timeline
  (`P<n>` before its task, `R<n>` after its task), or `None - fully unattended`.
  Always state the **longest unattended stretch**
  (the longest run of task rows between checkpoint rows in the Timeline,
  plus rough LOC) so the user can judge how long the implementation runs before
  they are needed.

Two blocks are OPTIONAL - include each when it would prevent a surprise,
omit it otherwise:

- **Risks / UNVERIFIED** - assumptions that could invalidate the plan and what
  would verify them.
- **Prerequisites** - environment, secrets,
  or manual setup/migrations the user must lay down before
  or during implementation.

Rules:
- The user-facing text must be understood without reading code
  or the task files; no internal jargon.
- "None" is valid only with a reason where the block asks for one.
- The At-a-glance is derived from the FINISHED plan:
  after editing the `## Timeline`, re-check its numbers and schedule.
- Keep it short: a handful of bullets per block, not a duplicate of the plan.

## Templates

`01_research.md` (written by the specifier; legacy dirs: written in
Part A1; current-format dirs: Part A1 appends `## Plan gap-fill`):

```markdown
---
type: research
title: <short title> — research
status: drafting | ready | blocked
---
Spec: [00_spec.md](./00_spec.md)

# Research

## Questions asked
- S1: <question> -> <answered | unverified | failed>
- scan-seed: <facts carried from the spec's initial scan, not re-asked>

## Findings
- [scout S1] <fact> — <file:line / URL>

## Gaps / UNVERIFIED
- <gap> — would be verified by <what>

## Handoff
Status: ready | blocked
Next: ./02_decisions.md
Open questions for planning: <none | list>
```

`02_decisions.md` (queue written in Part A2, resolved in Part B):

```markdown
---
type: decisions-gate
title: <short title> — decisions
status: awaiting-user
---
Spec: [00_spec.md](./00_spec.md)
Research: [01_research.md](./01_research.md)
Draft plan: [03_plan.md](./03_plan.md)

# Decisions gate

Answer each entry: set `Status: answered` and fill `Answer` (option letter or
your own decision) plus `Rationale` if you want it on record. Then re-run
`/plan` on this directory. Or resume `/plan` and walk the queue interactively —
answers are written here immediately; this file is canonical.

## Queue

### D1 - <title> [<kind: spec-amendment | design | scope | checkpoint | preference>]
Question: <the decision needed>
Context: <research/spec refs that bear on it>
Options:
- A: <option> — <consequence>
- B: <option> — <consequence>
Recommendation: <letter> — <rationale>
Affects: <spec sections; task ids; checkpoint ids>
Durable home: TBD (filled at the gate: `ADR: <slug>` | `code comment` | `spec only`)
Status: open
Answer:
Rationale:
```

`03_plan.md` (draft in Part A2, finalized in Part B):

```markdown
---
type: plan-overview
title: <goal in a few words>
---
Spec: [00_spec.md](./00_spec.md)
Research: [01_research.md](./01_research.md) · Decisions: [02_decisions.md](./02_decisions.md)
# Plan
Date: YYYY-MM-DD
Goal: <one line>
Plan format: detailed-v4
Plan status: draft (awaiting decisions gate) | ready

## At a glance

**User-facing changes**
- <plain language: what the user sees, exact entry point, before -> after; or "None - <why internal only>">

**Architectural changes**
- <modules/files, interfaces/signatures, data flow; include breaking changes, dependency changes, and schema/data/format migrations here; or "None">

**Estimated size**
- ~<low>-<high> production LOC (<confidence>), <F> files, <T> tasks; per-row detail in the Timeline

**User interactions**
- <None - fully unattended | P<n> before T<n>, R<n> after T<n>; longest unattended stretch T<a>..T<b> (~<N> LOC)>

## Context (applies to every task)
- Goal / success shape: <what success looks like for the whole plan>
- Non-goals: <explicitly out of scope>
- Architecture / conventions: <facts from research/scout, with file:line or URL>
- Build / test / lint commands: <exact commands; state if none exist>
- Environment facts: <repo/tooling facts that affect every task>
- Global decisions: <decision IDs and one-line statements that bind all tasks, each with its durable-home ref — e.g. `D<n> … (ADR: <slug>)`, `D<n> … (code comment)`, `D<n> … (spec only)`>
- Definitions: <task / brief / budget and any domain terms>

## Timeline
<one row per task, prototype, and review barrier, in execution order; when there are no accepted checkpoints only task rows appear>
| id | kind | title | depends on | files | success check / user test | size | notes |
|----|------|-------|------------|-------|---------------------------|------|-------|
| P1 | prototype | [P1 - <title>](./03_plan_P1_<slug>.md) | - | <exact paths> | user test: <exact commands + observable> | <files / lines / brief tokens> | <decision #>; makes <affected task ids> provisional |
| T1 | task | [T1 - <title>](./03_plan_T1_<slug>.md) | P1 | <exact paths> | <command/observable> | <files / lines / brief tokens> | Provisional until: P1 |
| R1 | review | User review barrier - <what to inspect/test> | T1 | - | user test: <what to inspect/test> | - | <decision #>; makes <later task ids> provisional |
| T2 | task | [T2 - <title>](./03_plan_T2_<slug>.md) | T1 | <exact paths> | <command/observable> | <files / lines / brief tokens> | - |

## Findings log (planning)
- [scout] fact - source (file:line / URL)

## Decision log (planning)
| # | decision | durable home | rationale | decider (agent|user) | status (JUSTIFIED | NEEDS_USER resolved) |

## Coverage check
| requirement / user goal | task(s) | how verified |
|-------------------------|---------|--------------|

<map prototype/checkpoint risks to the checkpoint id in the task(s) column>

## Handoff
Status: blocked | ready
Next: ./04_impl.md
```

Every task is a SEPARATE file `03_plan_T<n>_<slug>.md`
and every accepted prototype is a SEPARATE file `03_plan_P<n>_<slug>.md`
(the `03_plan` prefix keeps `03_plan.md` itself first in sorted listings:
`.` sorts before `_`); the overview never contains the briefs.
The Timeline title cell links the task or prototype file
(a `kind: review` row has no file and no link);
every task/prototype file links back to `03_plan.md` (minimal OKF:
relative Markdown links).

`03_plan_T<n>_<slug>.md` (one per task):

```markdown
---
type: plan-task
title: <task title>
id: T1
---
Plan: [03_plan.md](./03_plan.md)
# T1 - <title>

**Depends on:** <id or ->
**Provisional until:** <checkpoint id (P<n>/R<n>) or ->  (drafts also: open D<n>)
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

**Pinned decisions:** <decision ID + one-line statement + durable-home ref (e.g. `(ADR: <slug>)`, `(code comment)`, `(spec only)`), for decisions binding this task only>
**Edge cases / failure modes:** <named cases and required behavior>
**Tests / acceptance criteria:** <each test/command with exact assertions, expected values, expected output>
**Success check:** <the single command or observable gate>
**Review focus:** <what a fresh reviewer must scrutinize>
**Out of scope:** <what this task must not change>
**References:** <optional: exact sources, file:line or URL>
```

`03_plan_P<n>_<slug>.md` (one per accepted prototype;
in the Timeline only as a `kind: prototype` row, never as a task):

```markdown
---
type: plan-prototype
title: <prototype title>
id: P<n>
---
Plan: [03_plan.md](./03_plan.md)
# P<n> - <title>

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

`05_adr_<slug>.md` (one per ADR-homed `D<n>`, written in Part B step 5b;
numbering/location at promotion is the orchestrator's job):

```markdown
---
type: adr-draft
title: <short title>
source: D<n>
supersedes: NNNN (optional — only when this decision replaces an existing ADR)
---
# ADR: <short title>

<1-3 sentences: the context, the decision, and why — enough that a future reader is not surprised.>

## Considered options (optional)
- <option> — <why rejected>

## Consequences (optional)
- <what follows from deciding this>
```

## Task brief rules

- The task file plus the `## Context (applies to every task)` section of
  `03_plan.md` must be self-contained.
  Never write "see Findings log" or "see Decision log" inside a task file;
  those logs are the audit trail, not a dependency.
- Put the facts the implementer needs directly in
  `Current state (verified)` with exact `file:line` or URL citations.
  Mark anything scout could not confirm `UNVERIFIED`.
- Facts an implementation step depends on verbatim — third-party API types,
  defaults, and signatures, and repo structures a step references — get the
  same citation discipline: cite the library's own source for API details
  (never a downstream usage example or an inference from a type name), and read
  the cited definition itself, not a summary of it.
- A fact that cannot be cited that way is marked `UNVERIFIED` in the step and
  phrased as an instruction to confirm it before coding against it.
- `Files` names exact create/modify/read-first paths
  and line ranges where useful.
  `Interfaces` pins exact `Consumes`/`Produces` names, signatures,
  and types so later tasks do not invent symbols.
- `Pinned decisions` lists only decisions that bind this task, by decision ID,
  a one-line statement, and its durable-home ref (`(ADR: <slug>)` /
  `(code comment)` / `(spec only)`).
  Global decisions stay in the overview's global context,
  likewise with their home refs — the implementer must be able to honor each
  home (a comment at the site, an ADR followed) from the brief alone,
  without reading the logs.
- `Tests / acceptance criteria` names each test
  and its exact assertions/expected values.
  With no test framework, name the exact command/observable and expected output;
  do not invent one.
- If docs must change in the same task (for example, a format change),
  include them in `Files` and the acceptance criteria.
- The implementer should not need to read the Findings/Decision logs to do the
  work.
- Every task file starts with `Plan: [03_plan.md](./03_plan.md)`
  and uses one `# <id>` heading; the overview `## Timeline` is the only
  task/prototype list.
- Prototype docs follow the same self-containment rule
  and start with the same `Plan:` pointer.
  A prototype is never a task: it appears in the Timeline only as its one
  `kind: prototype` row, whose title cell links it.
- Tasks expected to change after a checkpoint carry
  `**Provisional until:** <checkpoint id>`;
  tasks depending on an open gate decision carry the `D<n>` there in the draft
  (removed at finalize once answered).
  The brief is still complete and implementable as a fallback shape.
- `## Timeline` is the only schedule and the only place a review barrier
  (`kind: review`, `R<n>`) is declared;
  task files do not duplicate barrier flags.

## Self-review before handoff

Do not declare the plan settled until every line passes:

- Coverage: every requirement/goal from `00_spec.md` (and every research gap
  that matters) maps to at least one task or checkpoint.
- Size: every task passes the budget, or has a written `D<n>` queue entry
  explaining why it cannot be split.
- Gate: `02_decisions.md` has no open/ambiguous entry;
  spec amendments from answers are applied and the spec is frozen;
  every `D<n>` appears in the final Decision log;
  no draft file remains provisional on a decision.
- Durable homes: every resolved `D<n>` carries a
  `Durable home:` (`ADR: <slug>` | `code comment` | `spec only` —
  no `TBD` survives the gate); `05_adr_<slug>.md` drafts are 1:1 with the
  ADR-homed decisions and each passes the bar
  (hard to reverse AND surprising without context AND a real trade-off;
  all three); every ADR draft's `source: D<n>` is an answered decision in the
  resolved queue; each task's pinned decisions and the overview's global
  decisions show their home refs.
- At a glance: `03_plan.md` opens with `## At a glance` right after the
  `Plan status:` line; all four required blocks are present, specific,
  and placeholder-free; the user-facing block is plain language with an
  observable entry point or an explicit `None - <why>`;
  the architectural block covers breaking changes, dependency changes,
  and data/schema/format changes when they exist;
  optional Risks/Prerequisites blocks appear only when material.
- At-a-glance consistency: the estimated LOC range and task count agree with the
  Timeline's task/prototype rows; the user interactions agree with the
  Timeline's checkpoint rows (or say `None - fully unattended` when there are
  none); the longest unattended stretch is a real run of task rows between
  checkpoint rows in the Timeline.
- Self-containment: every task has current state, already-done notes,
  exact files, interfaces, implementation steps, pinned decisions, edge cases,
  tests, success check, review focus, and out-of-scope.
- Specificity: a medium model could implement it from the brief without a
  clarifying question.
- Interface consistency: every `Produces` name/signature matches later
  `Consumes` entries; no undefined symbols.
- Dependency order: no cycles; every dependency is earlier.
- Decision trace: every decision that binds a task appears in its
  `Pinned decisions` or in the global context.
- No placeholders; no "see Findings log"; no unmarked guesses.
- Timeline/task-file parity: every `kind: task` row has exactly one
  `03_plan_T<n>_<slug>.md` and vice versa,
  and the link resolves with matching ids;
  every `kind: prototype` row links exactly one `03_plan_P<n>_<slug>.md`
  and vice versa; `kind: review` rows link no file.
- Timeline ordering: row order is execution order;
  every `depends on` names an earlier Timeline row
  and there are no ordering cycles; every prototype row's `Runs before` agrees
  with the next task row below it (`first` when it precedes T1)
  and no prototype row follows the last task;
  every review row sits immediately after its anchored task row with
  `depends on` naming that task.
- Prototype self-containment: every prototype has a hypothesis/risk,
  vertical slice, files, interfaces, implementation brief, user test script,
  success check, review focus, post-review options, and out-of-scope;
  it always ends in a user barrier.
- Provisional marking: every task affected by a checkpoint says
  `**Provisional until:** <checkpoint id>`.
- Checkpoint decision: the gate answer (or a JUSTIFIED "no checkpoints" decision
  ratified at the gate) is in the Decision log;
  no prototype lacks a user review barrier.
- No open `D<n>` entries.

## Settling

The plan is SETTLED when: no open scout requests;
`02_decisions.md` is resolved with no open entries
and every resolved `D<n>` carries a durable home
(ADR drafts 1:1 with ADR-homed decisions, each clearing the three-part bar);
`00_spec.md` is frozen with gate amendments applied;
every task has exactly one success check;
every task passes the size and self-containment checks;
every accepted prototype is self-contained and has a user barrier;
the Timeline resolves and has no ordering cycles;
the Coverage check is complete; the Timeline and the task/prototype files match;
and `03_plan.md`'s `## Handoff` says `Status: ready`.
Then show the user the At-a-glance impact summary, the Timeline,
the Decision log, and a short summary,
tell them to read the task/prototype files at their exact paths, and tell them:
**start a new session and run the implement skill**
(`/skill:implement` / `/implement`) with the plan directory.
Do not paste the whole plan into the chat, and do not start implementing here.

Rules: the plan is a decision record, not prose; one deliverable per task;
every task self-contained and verifiable without reading your reasoning;
plans may be amended later by the orchestrator with logged evidence,
so do not pretend they are immutable.
Part A never asks the user anything and Part B never finalizes with an open
queue — the envelope is empty, so anything material is a `D<n>` for the gate.
Trivial single-edit tasks skip the ceremony -
just say so and offer direct execution in a later session
(the implement skill's Step 0 trivial direct path or a default agent session);
you cannot execute it yourself in this planning session.
