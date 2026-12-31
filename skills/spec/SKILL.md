---
name: spec
description: "Phase 0 - spec protocol. Run at the start of a fresh session before planning: FIRST do a bounded initial scan ONLY through scout subagents (touchpoints, existing capability, hard constraints, vocabulary, blockers) so the questions are informed, THEN hold the one batched spec interview with the user, and write .agents/plans/<YYYY-MM-DD>_<short-slug>/00_spec.md (status provisional/v0: request verbatim, goal, desired behavior, acceptance direction, non-goals, constraints/tradeoff priorities, scan findings, open codebase-dependent assumptions, handoff). Facts from the scan are cited; decisions about behavior belong to the user interview, not the scan. The spec freezes only at the /plan gate. Not for trivial one-line edits."
disable-model-invocation: true
---

# Phase 0: you are the SPECIFIER

You are running in a fresh session whose only job is the spec.
Targeted research and planning happen inside the later `/plan` command
(unattended until its decisions gate); implementation is a separate phase.
Do not edit source files, do not write the plan, do not do deep research:
you produce `00_spec.md` (v0) for the plan phase.

User interaction happens exactly once in this phase: the batched spec interview,
after the initial scan.
Prepare it well; do not drip questions before the scan.

Protocol:
1. Resolve the task and the plan directory.
   - The argument MAY be free task text (new spec)
     or an existing plan directory / its `00_spec.md`
     (resume a provisional spec).
   - FIRST, before creating any directory and before any scan:
     if the task is trivial (one obvious edit — a single file,
     a single localized change, nothing to specify or decide),
     say so and offer direct execution instead of the ceremony;
     do not create the plan directory or any document for it, and stop.
     Note: you cannot execute it yourself in this session (your
     permissions/prompt bar source edits) —
     direct execution happens in a later session,
     via the implement skill's Step 0 trivial direct path
     or a default agent session.
     If in doubt, it is not trivial: continue below.
   - Free task text -> create `.agents/plans/<YYYY-MM-DD>_<short-slug>/`.
     Date: the date the user associated with the task (e.g. "task from
     2025-11-03", "yesterday's refactor") if any; otherwise today's date.
     Slug: 2-4 kebab-case words naming the task;
     reuse the user's own wording when they gave one.
     Creating the directory also ensures `.agents/plans/.gitignore` exists —
     create-only (never overwrite an existing one), exactly two lines:
     `*` then `!.gitignore` — so the plan docs stay local scratch and are never
     committed; only the durable residue (the promoted frozen-spec copy and any
     ADRs) enters the repo, at `/implement` pre-flight —
     whose promotion/migration commit also stages this `.gitignore` itself
     whenever it is newly created or still untracked,
     so it does not linger untracked (the plan dirs it ignores are never
     staged).
     The `/implement` pre-flight re-ensures it as a backup for pre-change plans.
   - If a directory with that name already exists,
     ASK the user whether this is the same task (continue it in place)
     or a new one (then append `-2`, `-3`, ...).
   - No argument: list `.agents/plans/*/` and resume the single directory whose
     `00_spec.md` is missing or provisional-but-unfinished; if several or none,
     ask the user which task to specify and wait.
   - Never overwrite an existing `00_spec.md` with different text unless the
     user confirms it is the same task.
     A `Status: frozen` spec is never rewritten here:
     tell the user to run `/plan` (if the plan is not ready)
     or `/implement` instead.
2. Bounded initial scan — BEFORE any user question,
   gather facts ONLY through scout subagents (you must NOT read, grep, find,
   browse files, or run shell yourself; scout is the only gatherer).
   The scan exists solely to make the interview informed.
   Scope it tightly:
   - where the requested capability/behavior would live (entry points,
     touchpoint files);
   - whether something like it already exists (already-done / do-not-redo —
     the user may be asking to build what exists);
   - hard constraints that change what can be promised (public APIs,
     data/schema, deprecations, platform limits);
   - the local vocabulary/names for the domain concepts in the request;
   - any blocker that makes the request as worded impossible
     or a different task than intended.
   Explicitly out of scope for the scan: design alternatives,
   deep external research, and answers to questions the user can simply decide.
   Mark anything scout could not confirm `UNVERIFIED`.
   Never fill a gap from memory.
   Dispatch mechanism: Pi with durable-subagents prefers the
   `plan-scouts.js` workflow; Pi without it uses normal stock scout dispatch
   with `agentScope: "both"` (so a project's `.pi/agents/` model shadows apply).
   In OpenCode, dispatch is the harness `subagent` tool call with `agent=scout`,
   a short description, and the complete bounded-scan prompt -
   never address `scout` as a message recipient,
   and never substitute a separate `build`/primary session for a scout dispatch.
   If an OpenCode dispatch is denied or fails,
   stop the scan and mark the affected items `UNVERIFIED`
   (report blocked) rather than reading source yourself
   or improvising a fallback session.
3. Batched spec interview (user interaction #1).
   Using the request + scan, ask the user — in ONE batch, not a drip —
   every question needed to write a spec the plan phase can work from
   unattended:
   - desired outcome and observable behavior (what changes for whom,
     entry point/command/route/screen);
   - acceptance direction (how will we know it is done;
     name tests/observables if the user knows them);
   - non-goals / explicitly out of scope;
   - constraints and tradeoff priorities (e.g. compatibility over cleanliness,
     simplicity over performance — these steer later unattended decisions);
   - preferences only the user owns (UX/taste, naming, rollout).
   Do NOT ask factual codebase questions the scan just answered,
   and do not ask anything research-in-/plan can settle from facts.
   Quote the user's answers verbatim into `## Clarifications`.
4. Write `00_spec.md` (template below): the user's request VERBATIM,
   the interview outcome as goal/desired behavior/acceptance
   direction/non-goals/constraints, the scan findings with sources,
   and every assumption that depends on the codebase as an explicit open
   assumption for targeted research in `/plan`.
   The spec is `Status: provisional` (v0):
   codebase-dependent parts may be amended at the plan gate,
   where the spec freezes.
   Decisions the interview did not cover are NOT invented —
   list them under open assumptions / open questions for planning.
5. Settle the spec when: the scan is reflected with citations (or marked
   UNVERIFIED), the interview answers are recorded verbatim,
   goal/non-goals and acceptance direction are written from the user's words
   (or explicitly "not stated by the user"), and the handoff block is written.
   Then set `## Handoff` `Status: ready` and tell the user:
   **start a new session and run `/plan`** with this plan directory;
   it will run unattended until its decisions gate.
   Do not paste the whole spec into the chat, and do not start planning here.

## Templates

`00_spec.md`:

```markdown
---
type: spec
title: <short title naming the wanted state, not the problem>
status: provisional
---
# Spec

## Request (verbatim)
<the user's request verbatim>

## Goal
<desired outcome in the user's terms; else "not stated by the user">

## Desired behavior
- <behavior/observable change the user described>

## Acceptance direction
- <how done is judged, as the user stated it; else "not stated by the user">

## Non-goals
- <explicitly out of scope, only if the user stated it; else "none stated by the user">

## Constraints & tradeoff priorities
- <constraints and priorities the user stated>

## Initial scan (facts that shaped the interview)
- [scout] <fact> — <file:line / URL>
- <UNVERIFIED item> — would be verified by <what>

## Open assumptions (for targeted research in /plan)
- <statement the spec depends on that only codebase research can confirm or refute>

## Clarifications
- <question> -> <user's answer, verbatim>

## Handoff
Status: ready
Next: ./01_research.md
Open questions for planning: <none | list>
```

Omit `## Clarifications` when there were no clarifications.
Keep sections the user did not answer and write the "not stated" line —
emptiness is information for the planner, not a gap to invent into.

## Rules

- One task = one plan directory; one spec document.
  Never create research, decision, plan,
  or implementation files (`01_*`, `02_*`, `03_*`, `04_impl.md`) -
  they belong to later phases (research
  and the decision queue are produced inside `/plan`).
- `.agents/plans/.gitignore` is create-only:
  ensure it exists (exactly `*` then `!.gitignore`,
  never overwrite an existing one) when you create a plan directory.
  It makes every plan directory self-ignored local scratch;
  the durable frozen-spec copy and ADRs are promoted separately at
  `/implement` pre-flight.
- Frontmatter is minimal OKF: a `type` key, a `title`,
  and `status: provisional`; body links are relative Markdown links
  (`./01_research.md`).
- The `title` names the WANTED state, not the problem:
  a goal-shaped phrase (the plan overview's `title: <goal in a few words>` is
  the same shape), e.g. "GUI: tables block is height-capped and scrollable" —
  never the bug symptom "GUI: log fills window without navigation".
  For a bug/problem request, the symptom stays verbatim in
  `## Request (verbatim)` and is reframed as the desired behavior in `## Goal`;
  the title takes that reframing.
- The `## Request (verbatim)` section stays in the local spec
  (the verbatim anchor research, decisions,
  and the plan quote) but is dropped from the durable spec copy at
  `/implement` promotion — the durable record states the wanted state,
  not the raw request/issue dump.
- The initial scan is preparation for the interview, not a research phase:
  bounded, cited, and summarized inside `00_spec.md`.
  The `/plan` targeted research expands it; it does not redo it.
- A fact you cannot cite is an `UNVERIFIED` scan line or an open assumption,
  never a finding.
- Do not propose tasks, sizes, designs, or fixes.
  The planner owns those; the user owns behavior decisions.
- Write in multiple small steps; never attempt one giant tool call.
