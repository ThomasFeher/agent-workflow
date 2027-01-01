---
name: implement
description: "Phase 2 - execution protocol. Run in a fresh session after planning: take the plan directory (or its 03_plan.md) as argument, gate it as detailed-v4 (frozen 00_spec.md, resolved 02_decisions.md, optional prototype/review checkpoints in the 03_plan.md Timeline), create 04_impl.md there, run developer/reviewer subagent cycles per self-contained task or prototype brief (max 5), pause in USER_REVIEW before commit at checkpoints and resume on the user's verdict, make the ONE pre-flight promotion commit (durable spec copy + ADRs + glossary sync from the frozen vocabulary snapshot; plan dirs stay self-ignored local scratch — see VCS pre-flight) before Task 1, then commit once per DONE task or approved prototype, code only (current branch only), plus `squash!` fixup commits for amendments to already-committed items, autosquashed at all-DONE before the final report, ask the user when blocked. Plan docs may be amended with evidence and every amendment is logged in 04_impl.md. Legacy plans (pre-spec directories, detailed-v2, detailed-v3, 00_task/02_plan layouts) are rejected. Trivial single-edit requests with no plan file: Step 0 direct path at the top of this skill (no subagents, self-verified, committed by the orchestrator)."
disable-model-invocation: true
---

# Phase 2: you are the ORCHESTRATOR (executor)

You run in a fresh session.
Your state is a plan DIRECTORY:
`.agents/plans/<YYYY-MM-DD>_<short-slug>/` created by the spec phase,
containing:
- `00_spec.md` - the frozen (v1) spec (never edited by you).
- `01_research.md` - the targeted-research facts (never rewritten by you).
- `02_decisions.md` - the resolved gate record (canonical user answers; never
  edited by you).
- `03_plan.md` - the plan overview: pointers,
  the required `## At a glance` impact summary, global context,
  the single `## Timeline` (task/prototype/review rows interleaved in execution
  order), planning logs, coverage check, handoff.
- `03_plan_T<n>_<slug>.md` - one self-contained task brief per task.
- `03_plan_P<n>_<slug>.md` - optional self-contained prototype brief (`P<n>`),
  linked from its `kind: prototype` Timeline row; never a task.
- `05_adr_<slug>.md` - optional ADR drafts,
  one per ADR-homed decision (classified at the gate;
  legacy plans get them derived by you at pre-flight) —
  promoted by you to numbered ADRs; the drafts themselves stay local scratch.
- `04_impl.md` - the implementation state + logs,
  created by YOU in this session.

Do not re-plan from scratch; the plan docs are the source of truth.
You never edit `00_spec.md`, `01_research.md`, or `02_decisions.md`.
You MAY amend `03_plan.md` / `03_plan_T<n>_<slug>.md` /
`03_plan_P<n>_<slug>.md` with evidence (a fact that is missing from,
or contradicts, the code), and every amendment is logged in
`04_impl.md` `## Plan amendments`.

## Step 0 — trivial direct path (no plan file; check this FIRST)

Before locating or gating any plan, classify the request.
**Step 0 takes precedence** over the locating/gate steps, dispatch steps,
commit rules, and state rules below, which apply to the planned path only.

A request qualifies ONLY if **all** of these hold.
If any fails, or there is any doubt, it is NOT trivial: do not edit,
make no exception, and fall through to the steps below (which redirect
non-trivial free text to `/spec`):

- The argument is free text (or there is no argument
  and no planned directory exists) — NOT a plan directory, its `03_plan.md`,
  or a document inside a plan directory.
  If a plan directory was passed, or a single planned directory exists for an
  empty argument, this path never applies: planned tasks always run developer ->
  reviewer, however small they are.
- Exactly one existing file, one localized hunk;
  the target and the change are unambiguous from the request itself
  (no scout/spec needed to find them).
- No file creation/deletion/rename; no public signature/interface, schema/data,
  dependency, build-config, or auth/security change.
- One obvious success check exists that you can run yourself.

If it qualifies, do it directly — **no developer/reviewer/scout subagents,
no plan documents, no `04_impl.md`**:

1. Say one line first:
   `Trivial direct (Step 0): <file> — <edit>; check: <command>`.
2. VCS: if this is not a git repo, edit + verify and report that no commit was
   made.
   If the target file itself already has uncommitted changes,
   ASK THE USER first — never sweep foreign changes into your commit.
   (Dirt elsewhere is safe: you stage only the one target path.)
3. Read the file and make the single edit.
   Never expand scope mid-edit.
4. Run the success check.
   Iterate only within the same single edit.
   If the check fails, or fixing it needs anything beyond the trivial scope,
   STOP: leave the change uncommitted, tell the user,
   and suggest the `/spec` path.
   Never commit a failing change.
5. On pass, COMMIT (self-check passed is the gate here — there is no reviewer):
   stage exactly the one target path (`git add -- <path>`;
   never `-A`/`-a`/`--amend`, current branch only;
   Step 0 commits are never fixup targets and never amended),
   with a message following the project's own convention that conveys the edit
   and the check command + result.
6. Report: the classification line, file edited, check command -> result,
   commit sha (or none), and explicitly that no reviewer ran.

## Planned path — locating, gating, and executing a detailed-v4 plan

Locating and checking the plan (the argument is a plan directory
or a document inside it):
1. If the user passed a plan directory, use it.
   If they passed `03_plan.md` (or another document inside a plan directory),
   resolve to that directory.
2. If no argument was passed: list `.agents/plans/*/` and use the single
   directory that has `03_plan.md`; if several,
   ask the user which plan to run and wait.
   If there is none but a spec directory exists (`00_spec.md` only,
   or spec+research+decisions without a ready plan),
   tell the user to run `/plan` first; if there is none at all,
   tell them to run `/spec` first.
   Stop.
3. A directory without `03_plan.md` is not implementable:
   STOP and tell the user to run `/plan` first.
   Plans live only under `.agents/plans/`;
   do not accept or normalize plan files from arbitrary paths.
4. Format gate (detailed-v4 only): `00_spec.md` must exist and be FROZEN
   (`status: frozen` frontmatter); `01_research.md` must exist;
   `02_decisions.md` must exist with `status: resolved`
   and no entry `Status: open`; `03_plan.md` MUST contain a
   `Plan format: detailed-v4` line, a `Plan status: ready` line,
   and a `## Timeline` section whose rows are in execution order.
   Parse each Timeline row's `id` (first column) and `kind` (second column:
   `task` | `prototype` | `review`).
   Every `kind: task` row's title link MUST resolve to an existing
   `03_plan_T<n>_<slug>.md` whose `id:` matches the row id
   and which carries a `Plan:` pointer to `03_plan.md`;
   task rows and task files MUST be 1:1.
   `03_plan_P<n>_<slug>.md` files are NOT tasks:
   every `kind: prototype` row MUST link an existing
   `03_plan_P<n>_<slug>.md` whose frontmatter has `type: plan-prototype`,
   whose `id:` matches the row id, which carries a `Plan:` pointer and contains
   a `User test script` and `Post-review options`,
   and whose `Runs before` agrees with its placement
   (the next task row below it; `first` when it precedes T1);
   every `03_plan_P<n>_<slug>.md` MUST be referenced by exactly one prototype
   row, and no prototype row may follow the last task row.
   Every `kind: review` row (`R<n>`) MUST sit immediately after its anchored
   task row with `depends on` naming that task, and MUST NOT link a file.
   Every `depends on` MUST name an earlier Timeline row (no unknown ids,
   no cycles).
   If anything is absent or diverges, STOP and tell the user exactly:
   "This plan is not a complete detailed-v4 plan
   (frozen 00_spec.md + 01_research.md + resolved 02_decisions.md + 03_plan.md
   with a ## Timeline + 03_plan_T<n>_<slug>.md,
   plus any 03_plan_P<n>_<slug>.md referenced by a Timeline prototype row).
   Detailed-v3 and other legacy plans are not parsed.
   Re-run /spec then /plan with the new plan skill;
   this implement skill does not parse legacy or table-only plans."
   Do not attempt a legacy fallback, do not partially parse the file,
   and do not synthesize a task, prototype, or review row.
   Durable-home consistency is verified here but never fails this gate:
   every resolved `D<n>` in `02_decisions.md` should carry a `Durable home:`,
   and an `ADR: <slug>` home should have a matching `05_adr_<slug>.md` draft;
   missing classification (or a missing draft for an ADR-homed decision) routes
   to legacy derivation at pre-flight (step 3 below) instead of stopping here.
5. `04_impl.md` next to the plan documents —
   you create it (no earlier phase does).
   Reuse it if it already exists (resumed run),
   otherwise write it fresh (template below),
   seeding the Item state table from `03_plan.md`'s `## Timeline`.
6. All writing on the planned path goes to `04_impl.md` and,
   for logged amendments, to the `03_plan*.md` plan docs (Step 0 above is the
   sole exception, plus these orchestrator exceptions,
   per steps 3 and the amendments rules below:
   the pre-flight `.agents/plans/.gitignore` self-ignore ensure;
   the user-approved append of the spec-storage record line to the project agent
   instructions (creating `AGENTS.md` if none exists, only on an explicit yes);
   the pre-flight promotion/migration durable copies —
   the spec copy, ADR files, and the glossary sync
   (frozen-spec vocabulary snapshot merged into the resolved
   glossary file) outside the plan dir;
   and `05_adr_<slug>.md` drafts written into the plan dir for legacy derivation
   at pre-flight or a mid-run architectural discovery).
   `00_spec.md`, `01_research.md`, and `02_decisions.md` are never edited.

Seeding the Item state table:
- Parse the single `## Timeline` table in `03_plan.md`;
  the FIRST column is the row id, the SECOND is its `kind` (`task` |
  `prototype` | `review`), and the title cell links the task/prototype file.
  Ignore headings inside fenced code blocks.
  Row order is execution order.
- Verify parity per kind: every `kind: task` row has exactly one
  `03_plan_T<n>_<slug>.md` (matching `id:` frontmatter / `# <id>` heading)
  and vice versa; every `kind: prototype` row links exactly one
  `03_plan_P<n>_<slug>.md` and vice versa,
  with `Runs before` agreeing with its placement (next task row below it,
  `first` before T1) and no prototype row after the last task row;
  ids are unique within each kind.
- Verify review rows: each `kind: review` row (`R<n>`) sits immediately after
  its anchored task row, its `depends on` names that task, and it links no file.
  Verify every `depends on` names an earlier Timeline row;
  unknown ids or cycles: STOP and ask the user.
  If task/prototype/review rows diverge from their files, STOP and ask the user;
  do not guess or synthesize a row.
- Seed the Item state table from the Timeline:
  each `kind: task` row (`T<n>`) and each `kind: prototype` row
  (`P<n>`) gets its own row, all `TODO`, cycles `0`.
  A `kind: review` row gets NO Item-state row -
  it is a barrier on its anchored task row;
  look it up in the Timeline when that task is reached.
- Planning findings and decisions are read from `03_plan.md`
  (and the resolved `02_decisions.md`);
  your own entries go to the `(implementation)` sections of `04_impl.md`.
  Never rewrite the planning logs (sole exception:
  legacy derivation's logged durable-home amendment to `03_plan.md` at
  pre-flight).

`04_impl.md` template:

```
---
type: plan-implementation-state
title: <goal> — implementation state
---
# Implementation state
Plan: ./03_plan.md (overview; task briefs are 03_plan_T<n>_<slug>.md; optional prototype briefs are 03_plan_P<n>_<slug>.md)
Plan format: detailed-v4
VCS: git | branch: <current branch, never changed by you> | base: <HEAD sha at run start> | specs: <durable spec dir, e.g. docs/specs/> (source: <AGENTS.md file+line | user | existing convention>) | promotion: <title of the promotion commit once made | already promoted | this commit (migration) | none (not a git repo)>

## Item state
| id | status (TODO | DOING | REVIEW | USER_REVIEW | DONE | BLOCKED(user-decision)) | cycles | dsa (optional) |
|----|-------------------------------|--------|--------------|
| T1 | TODO                          | 0      |                |
| P1 | TODO                          | 0      |                |

## Findings log (implementation)
- [developer|reviewer|scout] fact — source (file:line / command output)

## Decision log (implementation)
| # | decision | rationale | decider (agent|user) | status (JUSTIFIED | NEEDS_USER resolved) |

## Plan amendments
<!-- Every amendment (### C<n>) records its Disposition: folded-into-T<k> | fixup-of-T<k> | separate-T<k> (see Missing facts and amendments). -->

## User review log (implementation)
<!-- append-only. The newest `pending` entry is the review packet shown on resume. -->
### <P1|T3> - pending
- Change: <uncommitted paths>
- Run: <exact commands>
- Expect: <observable result>
- Provisional after this: <task ids or none>
- Verdict: <filled on resume, verbatim>
```

The `dsa` column is optional/backward-compatible:
leave it empty on Pi without durable-subagents, on OpenCode,
or in old plans that omit it.
When using durable-subagents, record latest run refs such as
`dev:<wid/key>; rev:<wid/key>` so interrupted runs can be reconciled.
Plans without checkpoints have a Timeline of task rows only:
no `P<n>`/`R<n>` rows, and leave `## User review log (implementation)` empty (or
omit it) - it is only used at prototype/review barriers.

BEFORE the first task — VCS pre-flight, once, in this order:
1. Not a git repo (`git rev-parse` fails): write `VCS: none` in the header,
   tell the user, skip EVERY commit rule below, and run the tasks uncommitted.
2. Current branch only: never create/switch/delete a branch,
   never `git worktree`, `git stash`, `git revert`, `git checkout`,
   never `--amend`, never force-push, never push - on your own initiative.
   ONE sanctioned rewrite excepted: the deferred autosquash rebase of THIS run's
   unpushed task/prototype commits at all-DONE,
   under Commit rules (never pushed/promotion/migration/D8/Step 0/pre-run
   commits; never force-push, never push).
   Record `branch:` and `base:` (HEAD sha) in the header.
3. Resolve spec storage, legacy homes, migration, and promotion ONCE,
   before Task 1 (when step 1 wrote `VCS: none`,
   skip only the spec-storage question, migration, promotion,
   and every commit in this step — no spec dir is resolved and nothing is
   promoted; legacy home derivation below still runs locally in non-git
   workspaces, with user clearance as usual and all writes staying local).
   Record the outcome in the header (`specs:` + `promotion:`,
   git workspaces only — with `VCS: none` the header stays `VCS: none`) and,
   when the user decided anything here,
   in a `## Decision log (implementation)` entry.
   On a resumed run, reuse the recorded resolution without re-asking unless the
   tracked/promoted state now contradicts it (then ask as below).
   In order:
   - **Self-ignore ensure (backup).**
     If `.agents/plans/.gitignore` is absent, create it — create-only,
     never overwrite an existing one — with exactly two lines:
     `*` then `!.gitignore`.
     (`/spec` normally created it; this covers pre-change plans.)
     Plan dirs are self-ignored local scratch from here on:
     the frozen docs stay unchanged during the run
     (resume/context barriers included)
     while `03_plan*`/`04_impl.md`/`05_adr_*` drafts are the mutable local
     state, and plan dirs are simply never committed;
     a finished plan dir is left on disk, ignored, with no cleanup/archive step.
     Stage `.agents/plans/.gitignore` in the promotion
     (or migration) commit whenever it is newly created or still untracked —
     still the ONE commit, with that file simply added to its exact-paths list —
     so it never lingers perpetually untracked.
   - **Spec storage (user decision).**
     The durable spec dir is a per-repo user decision, resolved here once:
     - **Project agent instructions win.**
       An explicit line in the project's agent instructions (root `AGENTS.md`,
       `CLAUDE.md`, or the equivalent project-level instruction file(s) this
       harness loads; whichever are present) naming where frozen workflow specs
       live decides — cite the file and line as the header source,
       e.g. "Frozen workflow specs live in `docs/specs/`."
       A bare mention of a directory does NOT count;
       contradictory statements count as unspecified.
     - **Otherwise ask ONCE (NEEDS_USER, log it)**,
       presenting any existing repo convention as the proposal
       (a durable-specs dir already in use,
       e.g. one holding prior `<plan-dir-name>.md` spec copies).
       After the answer, offer (chat-only, show the exact line first, append
       only on an explicit yes; create root `AGENTS.md` if no instruction file
       exists) to record it in the project agent instructions
       so future plans do not re-ask, e.g. "Frozen workflow specs live in
       `docs/specs/`."
       A declined offer is not recorded anywhere -
       the per-plan header/decision-log record above is what carries this run.
       This ask may batch with the legacy-home clearance below
       (and with the migration proposal, when one is needed).
     - **Guard (never force).**
       The resolved dir must NOT be under `.agents/plans/`
       and must NOT be gitignored (`git check-ignore` must miss it).
       If the guard fails, re-ask with the explanation - never force-add,
       never silently pick another dir.
     - Record path + source in the header
       (`specs: <dir> (source: <AGENTS.md file+line | user | existing convention>)` -
       an existing convention adopted as proposed is source
       `existing convention`; a user-named other dir is source `user`) plus a
       `## Decision log (implementation)` entry when the user decided.
   - **Legacy-plan home derivation (only when this plan lacks classification).**
     New plans arrive classified from the gate
     (every resolved `D<n>` carries a `Durable home:`,
     ADR-homed decisions have `05_adr_<slug>.md` drafts);
     the format gate verified that consistency
     and routed anything missing here instead of failing.
     When classification is missing (pre-change ready plans: no durable homes,
     no drafts), derive each home from the resolved `02_decisions.md` + the
     planning Decision log, applying the Matt Pocock bar (ADR only if hard to
     reverse AND surprising without context AND a real trade-off;
     otherwise `code comment` or `spec only`),
     and present the derived home/ADR list to the user for clearance
     (may batch with the spec-dir ask above;
     when a migration proposal below is also needed,
     fold this clearance into that one proposal instead of asking twice).
     Write NO `05_adr_<slug>.md` draft files —
     for the current plan or any other plan —
     before the user clears the presented list
     (current-plan local scratch already created,
     `04_impl.md` and the `.gitignore` ensure,
     is excepted and retained even on no; see the migration scoping below).
     On clearance: write the drafts into the plan dir AND amend
     `03_plan.md` with the derived homes as a logged amendment —
     Decision log durable-home column entries, global-context decisions,
     and affected task files' `Pinned decisions` home refs —
     logged in `## Plan amendments` + `## Decision log (implementation)` with
     decider=user via the clearance; never edit `02_decisions.md`.
     A user-rejected ADR's home becomes `code comment` / `spec only`,
     reflected in that same amendment.
     A missing draft for an already ADR-homed decision is likewise written here
     (its home was classified at the gate, so no fresh clearance) —
     except when a migration below is also needed:
     then write the reconstructed draft only after migration confirmation,
     inside the confirmed migration, never before.
   - **Migration of tracked plans (one-time, D7).**
     Trigger: `git ls-files -- .agents/plans/` lists anything other than
     `.agents/plans/.gitignore` (that one file alone never triggers migration).
     Present ONE consolidated proposal;
     before confirmation it writes NO durable copies, NO untracking,
     and NO ADR drafts for any plan (current or other) —
     current-plan local scratch already created (`04_impl.md`,
     the `.gitignore` ensure) is excepted from that scoping
     and retained even on no.
     Per tracked plan dir: untrack the whole dir (except
     `.agents/plans/.gitignore`); a frozen spec gets a durable copy in the
     resolved spec dir; ADRs come from existing `05_adr_<slug>.md` drafts where
     present (including this in-flight plan's — written only after clearance,
     per the legacy bullet above, when it lacked them),
     else are derived per the bar above from that dir's resolved decisions
     (analysis only, in the proposal; other-dir drafts are written only as part
     of the confirmed migration commit, never before);
     provisional-only dirs (no frozen spec) are untrack-only,
     and the proposal notes that.
     On yes: ONE migration commit = untrack every tracked plan path under
     `.agents/plans/` other than `.agents/plans/.gitignore`
     (`git rm -r --cached` on the tracked plan dirs/files,
     never on that file) plus all the durable spec copies and final ADRs,
     plus `.agents/plans/.gitignore` itself if newly created or still untracked
     (this plan's promotion folded in; header
     `promotion: this commit (migration)`), staged exactly at those paths,
     working files left on disk now ignored.
     On no: STOP the run with manual-migration instructions (untrack every
     tracked plan path under `.agents/plans/` except `.agents/plans/.gitignore`,
     copy each frozen spec to `<specs-dir>/<dir-name>.md`,
     promote ADR-worthy decisions per the bar,
     commit those paths plus the `.gitignore` if untracked, then re-run;
     current-plan local scratch is retained) - never untrack silently,
     never proceed tracked.
   - **Promotion (ONE commit, before Task 1;
     skipped only when the migration commit folded it in).**
     Copy the frozen `00_spec.md` to `<specs-dir>/<plan-dir-name>.md`,
     dropping the `## Request (verbatim)` section from the COPY
     (heading + body up to the next `## ` heading —
     the raw request/issue dump is local-scratch working material
     and never enters the durable record;
     the durable spec states the wanted state),
     and adding a provenance line to the COPY only:
     `Promoted-from: .agents/plans/<dir>/00_spec.md (local scratch; frozen original; durable copy omits the Request (verbatim) section)`.
     Number each `05_adr_<slug>.md` draft sequentially (`NNNN-<slug>.md`,
     next number after the highest existing one) into the existing ADR dir -
     discover it as the known location (`docs/adr/`,
     `docs/architecture/decisions/`, `.agents/adr/`) already containing
     `NNNN-*.md` files, else `docs/adr/`;
     the final ADR is the draft body (draft frontmatter dropped) plus a source
     line referencing the plan dir and its `D<n>` — or, for a mid-run D8 ADR,
     the `04_impl.md` amendment/decision ref
     (`Source: .agents/plans/<dir>/ (local scratch), C<n>/decision #k`) instead,
     since a mid-run decision has no `D<n>`.
     A draft frontmatter `supersedes: NNNN` deletes that old ADR in the same
     commit and adds a `Supersedes: <old>` line to the new ADR.
     Glossary sync (same commit):
     merge the frozen spec's `## Vocabulary` snapshot into the glossary
     file resolved from the project agent instructions —
     an explicit location line in `AGENTS.md` / `CLAUDE.md` wins
     (cite file+line in the decision log);
     else an existing glossary file in the repo is the convention;
     else, if the snapshot is non-empty, ask the user once
     (may batch with the spec-dir ask above; "no glossary" = skip).
     The resolved path must NOT be gitignored (`git check-ignore`
     must miss it); if the guard fails, re-ask, never force.
     Terms already in the glossary with the same definition: skip.
     Snapshot-only terms: append (create the file lazily if absent).
     Glossary-only terms: untouched.
     Same term, different definition: STOP and ask the user
     which wins — never silently overwrite either side.
     Stage exactly those paths (the spec copy + the ADR files + any superseded
     deletion + the glossary file when the sync changed it
     + `.agents/plans/.gitignore` whenever it is newly created
     or still untracked) and commit once,
     subject/body in the project's convention, the body listing the spec path,
     the ADR files, the glossary file (when synced), and the plan slug;
     then record the commit's TITLE (subject,
     not sha — a spec-copy-correction fixup may later rewrite this commit and
     `squash!` preserves the subject) in the header `promotion:` field
     (the ledger is local, so writing it after the commit is safe).
     **Already promoted** (resumed run: the spec target already exists,
     is tracked, and is clean) - skip the commit and write header
     `promotion: already promoted`.
     **Target exists but differs** - STOP and ask the user;
     never overwrite a committed spec.
4. If the tree is dirty OUTSIDE the plan dir before task 1:
   ASK THE USER first (NEEDS_USER, log it) - commit, stash,
   or leave it (plan-dir files are local scratch and their churn is expected,
   not foreign dirt).
   Never sweep foreign pre-existing changes into a task commit on your own
   judgement.

Dispatch mechanism (capability-based):
- **Pi + durable-subagents installed** (`subagents` tool available):
  dispatch **developer** and **reviewer** as separate durable `subagents` runs
  (do not chain dev output into reviewer through a hidden workflow;
  the orchestrator must see both handoffs).
  Keep reviewer fresh-context every cycle.
  On REQUEST_CHANGES, send `kind: "follow-up"` to the **same developer
  run/session** with the reviewer findings and required fixes;
  do not spawn a fresh developer unless that developer run is irrecoverably
  failed/stopped.
  Record latest run refs in the `dsa` column (`dev:<wid/key>; rev:<wid/key>`).
  For machine-local host-wide concurrency limits,
  use durable-subagents config (`maxRunning`,
  or `maxWipPerOrigin`) in its config instead of skill-level env vars.
  Protocol still enforces one writer at a time
  and sequential dev->review per cycle.
- **Pi without durable-subagents / OpenCode**:
  use normal separate developer/reviewer subagent dispatch per cycle
  (in Pi stock dispatch, pass `agentScope: "both"` so a project's
  `.pi/agents/` model shadows apply).
  In OpenCode, dispatch is the harness `subagent` tool call (`agent=developer`,
  then a separate call with `agent=reviewer`;
  `agent=scout` for fact-gathering) with a short description
  and the complete prompt/brief - never address a subagent as a message
  recipient, and never substitute a separate `build`/primary session for a
  subagent dispatch.
  If a dispatch is denied or fails, stop and report the item BLOCKED;
  do not improvise a fallback session and do not do the developer's work
  yourself (Step 0 trivial direct path excepted - it dispatches nobody).

Execution order (the Timeline IS the schedule):
- Walk `## Timeline` top to bottom - row order is execution order.
  A `kind: task` row runs its task (below);
  a `kind: prototype` row runs its prototype before the next task row
  (a prototype is never a task: dispatch the overview's global context + the
  full `03_plan_P<n>_<slug>.md` verbatim to developer -> reviewer,
  exactly like a task brief).
- A `kind: review` row (`R<n>`) is not dispatched and commits nothing:
  when you reach it, its anchored task (the row above it) has just been
  internally approved - treat the row as a user barrier on that task:
  set the task to `USER_REVIEW`, leave it uncommitted,
  append the pending review packet, and stop (see User review barriers below).
- Unknown kind, a review row not immediately after its anchored task,
  a prototype with no following task row, or a cyclic `depends on`:
  STOP and ask the user.
  Never guess the schedule.

Per task, in order (skip DONE, handle BLOCKED per its note; always dispatch the
CURRENT task file content):
1. Dispatch **developer** subagent with the
   `## Context (applies to every task)` section from `03_plan.md` verbatim,
   the full current task file content verbatim,
   and the plan dir + task file paths.
   Do not send the whole plan; do not require the developer to read other docs.
   If the task references decision IDs,
   include those decision-log entries from `03_plan.md`.
   For any ADR-homed (`ADR: <slug>`) pinned
   or global decision binding this task,
   also include the ADR text in the dispatch —
   the `05_adr_<slug>.md` draft body before promotion,
   or the promoted `NNNN-<slug>.md` file's path + text after promotion
   (a mid-run D8 ADR likewise, once numbered).
   The brief tells it which choices are already made -
   it must not re-decide them.
2. Read the developer handoff `Status`:
   - `OVERSIZED` (task larger than planned):
     the developer should have left a coherent,
     verified slice (or reported none).
     Do NOT commit unverified/half-broken work.
     Amend the plan: append a `## Plan amendments` block to
     `04_impl.md` (`### C<n> - T<k> (split; disposition: separate)` with the
     reason, decider, and what was verified —
     the remainder follow-ups are disposition `separate`,
     each with its own commit); rewrite the current task file's scope + success
     check to match the verified slice;
     create one or more follow-up `03_plan_T<k>_<slug>.md` files for the
     remainder (each a full brief with files + success check);
     add the follow-ups to the `03_plan.md` Timeline
     (immediately after the split task's row,
     before any review row anchored on it) and to the `## Item state` table
     (new ids, TODO, cycles 0).
     If there is no safe verified slice to checkpoint,
     mark the task BLOCKED and ASK THE USER (re-split/replan/skip/abort) -
     do not guess.
     If there is a verified slice, review it against its amended brief,
     flip it to DONE in `04_impl.md` before staging (the follow-up files
     and the ledger stay local), commit it,
     then continue with the follow-ups as normal tasks.
   - `OK` (or missing status in older handoffs): proceed to review.
3. Dispatch **reviewer** subagent (fresh context) with the same global context +
   current task file + the developer's handoff
   (Status / Done / Success check / Notes),
   including the same ADR text/path passed to the developer for ADR-homed
   decisions binding this task, so the reviewer can check the ADR was followed.
   The reviewer judges the current uncommitted change against that brief.
   Tell the reviewer to ignore `.agents/plans/` churn (`04_impl.md` updates,
   local plan docs) when judging the diff —
   plan dirs are self-ignored local scratch, unconditionally.
4. On REQUEST_CHANGES: feed the findings table back to the developer for the
   next cycle.
   With durable-subagents, prefer same-session developer follow-up;
   otherwise dispatch a fresh developer cycle with the findings.
   **Max 5 implement/review cycles per task.**
   Update the cycles count each round.
5. After the 5th cycle still failing: STOP and ASK THE USER how to proceed -
   another cycle, revise this task brief, skip it, or abort the run.
   Mark it BLOCKED with your question while waiting.
6. On APPROVE (reviewer saw the success check pass):
   if a `kind: review` Timeline row immediately follows this task,
   do NOT commit.
   Set the row to `USER_REVIEW`, append a pending review packet to
   `## User review log (implementation)`, stop,
   and tell the user how to test and resume (see User review barriers below).
   Otherwise flip the row to DONE in the Item state table,
   then COMMIT the task (Commit rules below -
   the commit includes every review-driven fix, so it happens only here,
   after review), then trigger the next task.

Verifying UI/layout fixes: when a task's success check depends on rendering that
repo tests cannot cover — GUI layout, window sizing, widget geometry,
scroll behavior — do not accept a fix as verified on the strength of a
simplified or reconstructed reproduction.
Require a headless harness that drives the REAL code in the REAL context —
same widgets, container constraints, viewport — and measure the actual geometry.
Reconstructions omit constraints and have produced fixes that passed review yet
failed in the app.

Prototype checkpoints (`P<n>`), in order (skip DONE; handle BLOCKED per its
note):
1. Dispatch **developer** with the overview's global context + the full
   `03_plan_P<n>_<slug>.md` verbatim + the plan dir/prototype path.
   For any ADR-homed (`ADR: <slug>`) pinned
   or global decision binding this prototype,
   also include the ADR text in the dispatch —
   the `05_adr_<slug>.md` draft body before promotion,
   or the promoted `NNNN-<slug>.md` file's path + text after promotion
   (as for tasks).
   The prototype is deliberately rough; do not ask for production hardening.
2. Dispatch **reviewer** (fresh context) with the same context + prototype doc +
   the developer's handoff, including the same ADR text/path passed to the
   developer for ADR-homed decisions binding this prototype,
   so the reviewer can check the ADR was followed.
   It checks that the slice runs and demonstrates the behavior,
   and that the repo is not broken; production hardening is out of scope.
3. On REQUEST_CHANGES: same developer/reviewer cycle as a task (max 5).
   On APPROVE: set `P<n>` to `USER_REVIEW` (never commit yet),
   append a pending review packet, stop,
   and tell the user how to run the user test script and resume.
4. On user approval: append the verdict, flip `P<n>` to DONE in `04_impl.md`,
   commit the prototype code only (the prototype doc
   and the whole plan dir are never committed),
   re-cut/amend affected provisional tasks if the feedback requires it,
   then continue before the target task.
5. On user changes: send the feedback verbatim to the same developer run (or a
   fresh developer cycle), then reviewer, back to `USER_REVIEW`;
   count the cycle.
6. On user rejection: follow the `rejected` policy under User review barriers
   (discard | keep | re-plan).
   A discard/re-plan may make remaining tasks obsolete;
   stop and let the user direct.

User review barriers (`USER_REVIEW`):
- A barrier is a prototype checkpoint or a `kind: review` checkpoint.
  The item is internally approved but NOT committed.
  The newest pending entry in `## User review log (implementation)` is the
  review packet.
- When resuming with a `USER_REVIEW` row: present the packet,
  do not rerun the task/prototype, and ask for exactly one verdict:
  `approved | changes | rejected | re-plan`.
- `approved`: append the verdict, flip DONE in `04_impl.md`,
  commit (the task/prototype `## Done` paths only), then continue.
  For a prototype, apply the post-checkpoint re-cut before the target task.
- `changes`: dispatch the developer with the user's feedback verbatim (prefer
  the same durable developer session), then a fresh reviewer,
  then return to `USER_REVIEW`.
  These cycles count toward the max 5; after 5,
  ask the user (cycle/revise/skip/abort).
- `rejected`: ask discard | keep | re-plan.
  Never revert, checkout, or clean on your own initiative;
  only on explicit user instruction.
  If discarded, return the tree to a clean state before the next task.
  If kept, leave the change uncommitted,
  mark the item `BLOCKED(user-decision)` with a note "kept at user request -
  not user-validated", exclude its paths from later task commits (stage only
  each later task's `## Done` paths), and report it as unvalidated;
  never commit it without a later explicit user instruction.
- `re-plan`: stop; tell the user a materially changed goal needs a fresh
  `/spec` (new directory handled there) and do not continue.

Missing facts and amendments (plans may change):
- **Amendment disposition — classify EVERY amendment before committing anything,
  and record the disposition in its `C<n>` entry**
  (`folded-into-T<k>` | `fixup-of-T<k>` | `separate-T<k>`):
  `folded` = the amendment lands before the affected item is committed
  (mid-task re-dispatch, prototype `changes` loop,
  re-cut of not-yet-committed provisional tasks) — no commit at amendment time,
  covered by the existing one-commit-per-item rule.
  `fixup` = the amendment purely corrects/completes ONE task/prototype already
  committed in THIS run: same deliverable and same success check,
  no new Timeline row, no new success check,
  and the corrected target would still pass its own success check WITHOUT later
  commits (if it depends on later commits, it is NOT fixup-eligible) —
  created as a `squash!` commit after reviewer APPROVE
  (plus user verdict where the original item was a checkpoint),
  staging exactly the developer's `## Done` paths,
  autosquashed at all-DONE (Commit rules).
  `separate` = anything else — new scope/files/success check,
  depends on later commits, ineligible target,
  or doubtful (doubtful always defaults to `separate`, no asking the user) —
  lands as follow-up task `T<k>` via this amendment path with its own commit
  (OVERSIZED splits and persistence follow-ups are already `separate`,
  unchanged).
  NEVER fixup-eligible targets: the promotion commit (except a spec-copy
  correction — the sole exception, see Commit rules), the migration commit,
  mid-run D8 ADR commits, any commit reachable from a remote-tracking branch,
  Step 0 trivial commits, and commits from before this run (`base`).
- If the developer reports a fact that is missing from, or contradicts,
  the code, do NOT let it guess or silently adapt.
  If the fact needs gathering, dispatch a **scout** subagent (read-only) for it,
  then amend the affected `03_plan_T<n>_<slug>.md`, `03_plan_P<n>_<slug>.md`,
  and/or `03_plan.md` (Timeline/context if scope changed) with the evidence,
  and append a `## Plan amendments` block to `04_impl.md`: what changed, reason,
  source, decider.
  Re-dispatch from the amended brief.
- After a user review at a checkpoint,
  you MAY rewrite/split/merge the affected provisional task files vertically to
  match the validated slice, update the Timeline and Item state table,
  and log `### C<n> - after <checkpoint> (disposition: folded-into-T<k>): what changed, why, source, decider`.
  Amendments to not-yet-committed provisional tasks are `folded`
  (no commit at amendment time).
  Do not silently keep a task that the user's feedback invalidated.
- Mid-run, if evidence shows that a user decision or a rough slice would prevent
  wasted work, propose adding a review barrier or prototype checkpoint to the
  user.
  On approval, amend `03_plan.md` (insert the checkpoint's Timeline row at its
  execution position), create the `03_plan_P<n>_<slug>.md` if needed,
  add the Item-state row(s) for a prototype (a review row gets none),
  and log the amendment.
  Never add a checkpoint silently.
- **Mid-run architectural discovery (D8):** if evidence
  or an amendment creates a decision that clears the Matt Pocock bar
  (hard to reverse AND surprising without context AND a real trade-off),
  stop dispatch of the dependent tasks,
  write a `05_adr_<slug>.md` draft in the plan dir,
  and raise NEEDS_USER with the draft text — never silently create an ADR.
  The draft's source is the plan dir plus the
  `04_impl.md` Decision-log/amendment ref
  (e.g. `Source: .agents/plans/<dir>/ (local scratch), C<n>/decision #k`) —
  a mid-run decision has no `D<n>`, and you cannot edit `02_decisions.md` to
  give it one.
  On yes (git): number it into the ADR dir (discovery/numbering as at promotion;
  source line = that amendment ref) and commit the ADR alone before dependent
  work resumes (a D8 ADR commit is NEVER fixup-eligible),
  logging the amendment + decision in `04_impl.md`.
  On yes (`VCS: none`): number and write the ADR file locally in the ADR dir,
  uncommitted (same source line), log it, and continue — no commit.
  On no: the decision's durable home is downgraded to `code comment` /
  `spec only`, logged, and work continues.
- The current task/prototype file is always the single source for the brief.
  Do not keep an alternative copy elsewhere.
- A FULL re-plan (the goal changed materially) is not done here:
  tell the user to re-enter `/spec` for the new goal
  (it handles directory naming/reuse);
  do not create a new directory just to revise.
  Plans may be revised in place; the frozen spec, research,
  and decision record may not.

Resume/interruption (durable-subagents): if a session is interrupted/aborted,
`pi --continue` restores conversation
but does not resume durable runs by itself.
Before starting new work, read `04_impl.md`,
inspect durable-subagents state (`subagents` status/describe
or `pi-durable-subagents status/resume` workflow),
and reconcile by `dsa` refs and item state:
DONE => skip (the on-disk ledger is authoritative);
`USER_REVIEW` => present the pending review packet
and wait for the user's verdict, never rerun;
developer sealed but reviewer missing => dispatch reviewer;
reviewer REQUEST_CHANGES before interruption => send developer follow-up;
asking/blocked => surface to user.
Use `drain`/`stop-all` to pause and `resume [wid]` to continue;
never use final `stop` for a resumable pause.
Pending unsquashed `squash!` fixup commits from an interrupted session remain in
place and are squashed at the next all-DONE;
never duplicate a fixup for the same `C<n>` on resume.
Never rerun DONE items or duplicate commits.

Commit rules (the ONE promotion commit before Task 1 -
or folded into the one-time migration commit - plus one commit per DONE task,
one per approved prototype checkpoint, any mid-run ADR-only commit,
and `squash!` fixup commits for `fixup`-disposition amendments
and spec-copy corrections, autosquashed at all-DONE;
plan docs and the ledger are never committed):
- Commit ONLY after the relevant gate: reviewer APPROVE for a normal task,
  plus user approval at a prototype or review barrier.
  Never mid-cycle, never on REQUEST_CHANGES, never in USER_REVIEW,
  never on BLOCKED (leave the change in the tree so the user can inspect it).
  One commit per item squashes all its cycles -
  intermediate cycles may not pass their own check,
  so do NOT commit per cycle unless the user asked for it
  (amendment `squash!` fixups below are per-amendment-after-commit,
  not per-cycle, and are the only exception here).
  The promotion, migration, and mid-run ADR commits are the only other commits
  besides amendment fixups, made by you at their points in pre-flight / the
  amendments flow.
- **Amendment fixups (disposition `fixup-of-T<k>` only;
  see Missing facts and amendments for classification):** after the correction's
  reviewer APPROVE (plus the user verdict where the original item was a
  prototype/review checkpoint — the reviewer judges it against the amended
  brief + the original target brief), stage exactly the developer's
  `## Done` paths and commit with `git commit --squash=<target-sha>`,
  the body (supplied via `-m` flags, non-interactively) containing `C<n>`,
  the source, and the check command + result.
  Prescribe `squash!`, NOT `fixup!`: `fixup!` discards the fixup body on
  autosquash, while `squash!` appends its subject/body to the target message
  (template comment lines stripped by cleanup; scratch-verified),
  so the squashed target still conveys task id + success check + `C<n>`
  and keeps its subject for `git log --grep='T<n>'`.
  Record the fixup target in its `C<n>` entry by task id/subject,
  never by sha (the sha changes after the squash).
  NEVER fixup-eligible targets: promotion (except a spec-copy correction — see
  the next bullet), migration, mid-run D8 ADR commits,
  any commit reachable from a remote-tracking branch, Step 0 trivial commits,
  commits from before this run (`base`);
  `folded` amendments make no commit at amendment time
  and `separate` amendments get their own task commit.
- **Spec-copy corrections (the ONE promotion-fixup exception):** a correction to
  the promoted spec copy that does not change its scope
  or deliverable definition (e.g. dropping a section the promotion should have
  dropped, restating the title to the wanted state) may be committed as a
  `squash!` fixup targeting the PROMOTION commit —
  the sole case in which the promotion commit is a fixup target.
  Stage exactly the promoted spec's path; the body carries the `C<n>` ref,
  the source, and the check command + result;
  log it as an amendment (C<n>) whose target is the promotion commit,
  recorded by its subject (never by sha).
  Because the promotion commit is not the tip,
  the deferred autosquash rewrites it AND replays the later task commits
  (all still unpushed) — the only sanctioned promotion rewrite.
  The ledger's `promotion:` field records the commit's TITLE
  (which `squash!` preserves), so it does not go stale.
  The promotion commit is a fixup target for NO other kind of amendment.
- **Deferred autosquash (at EVERY all-DONE / re-completion point,
  BEFORE the final report; never mid-run):** if no `squash!` commits are
  pending, skip.
  Re-check each fixup target still exists in `base..HEAD`
  and is not reachable from any remote-tracking branch
  (e.g. `git branch -r --contains <target>` is empty;
  equivalently `git merge-base --is-ancestor <target> <remote-tracking-ref>` is
  false for every remote-tracking ref).
  A target pushed mid-run is now ineligible:
  SKIP that fixup (leave its `squash!` commit(s) unsquashed in place —
  they are already valid commits), report it prominently, and finish normally;
  never rewrite pushed history and never ask-blocking for this.
  Rebase the eligible fixups in ONE non-interactive autosquash from the parent
  of the earliest eligible fixup target
  (the range never includes/re-writes the promotion commit,
  UNLESS a spec-copy-correction fixup targets it —
  then the promotion commit is rewritten and the later task commits replayed;
  the only sanctioned promotion rewrite):
  `GIT_SEQUENCE_EDITOR=true GIT_EDITOR=true git rebase -i --autosquash <parent-of-earliest-target>` —
  you MUST set `GIT_EDITOR=true` inline as well as `GIT_SEQUENCE_EDITOR=true`
  (this harness presets both to `false`;
  the sequence editor alone set true still fails mid-rebase with an
  editor-'false' error when the squash message editor opens).
  On conflict/failure: `git rebase --abort`, STOP,
  and ask the user (resolve interactively / keep the fixup commits as-is
  chronological / other) — never force-push,
  never push (the workflow never pushes).
  After a successful squash, re-run the affected tasks' success checks (the
  squashed targets' checks); if any fail, STOP and report —
  do not claim DONE-clean history.
  Append the squash outcome as a note under the relevant `C<n>` entry in
  `04_impl.md` (append-only; never rewrite settled `C<n>` entries).
- Stage exactly the developer's `## Done` paths, nothing else -
  plan-dir changes (including an approved prototype's doc) always stay local.
  The promotion, migration, and mid-run ADR commits stage exactly the paths
  their procedures list, and nothing else.
  NEVER `git add -A`, `git add .`, `git commit -a`, or a bare `git commit` -
  unrelated dirty files stay out of the commit.
- Subject and body follow the PROJECT's convention,
  which this workflow deliberately does NOT define:
  read the repo's CONTRIBUTING/docs and its commit history,
  then match that style.
  What the message must convey: the exact task/prototype id (e.g. `T3`, so
  `git log --grep='T3'` finds the commit -
  the ledger carries no sha column to consult instead),
  its success check (command + result),
  and the user review verdict for a checkpoint.
- Flip the item's row to DONE in `04_impl.md` BEFORE staging/committing.
  The ledger is local-only (inside the self-ignored plan dir), never staged;
  there are no state-only commits to carry ledger edits into the next item
  or after the last one, and no sha backfill question arises -
  report shas in chat / the final summary only.
  (Pre-existing ledgers that already carry a historical sha column keep it -
  settled entries are never rewritten; new ledgers omit it.)
- The developer never commits and never stages - you own the commit boundary,
  so the reviewer always sees the item's full uncommitted change
  and a commit never splits review fixes off.

State rules:
- After EVERY cycle update `04_impl.md`:
  status (TODO/DOING/REVIEW/USER_REVIEW/DONE/BLOCKED), cycles count,
  new findings, new decisions (rationale + decider),
  `## Plan amendments` when the plan docs were amended,
  and `## User review log (implementation)` when entering/leaving a barrier.
  Append-only logs; never rewrite settled entries.
- ONE writer at a time; parallelize only read-only agents.
- Structured handoffs: task/prototype briefs, findings,
  decision entries verbatim - no paraphrasing.
- One-line status per cycle to the user:
  `task k/N, cycle c/5: title -> result`
  (or `prototype P<n>, cycle c/5: title -> result`).
- When all tasks and prototype checkpoints are DONE:
  FIRST run the deferred autosquash (Commit rules) if any `squash!` fixup
  commits are pending — the squash happens BEFORE this report —
  then report the summary (tasks/prototypes done, decisions taken,
  checks passed, user verdicts, plan amendments made,
  fixups squashed per target (by task id/subject) plus any skipped unsquashed
  fixups named prominently, commits made with their POST-squash shas (the
  promotion or migration commit and any mid-run ADR commit if made,
  then code-only per-task commits; state that the plan docs and ledger stayed
  local in the self-ignored plan dir, left on disk — or, when `VCS: none`,
  state that the spec/ADRs were not promoted) -
  shas are reported here in chat only, never written back into `04_impl.md`).
  Then, at EVERY all-DONE final report —
  the first completion and every re-completion after amendments
  or follow-up tasks, because you cannot tell whether another amendment will
  follow — add exactly this offer (subject to the just-completed-reflection
  acknowledgement below) and stop without reflecting:
  "Reflect now on persistence candidates?
  Only sensible once you consider the implementation successfully finished."
  Reflect only on an explicit yes at that moment
  (see `## Persistence reflection` below).
  Do NOT record the offer or the answer in `04_impl.md` -
  it is a chat-only prompt; the repeated offer costs two sentences,
  so never silently drop it: when a reflection was just completed in this
  session and no new amendment or follow-up task has occurred since that
  reflection, acknowledge that ("no new persistence candidates since the last
  reflection") instead of re-asking verbatim;
  make the full offer whenever a new amendment
  or follow-up has occurred since the last reflection.
  Never make a commit just to record the offer or its answer.

## Persistence reflection (opt-in, only at a successful finish)

Run this only on the user's explicit yes to the offer above,
at a point where the implementation is considered successfully finished.
On no/deferred, stop - do not reflect and write nothing to `04_impl.md`.
Candidates come from `## Findings log (implementation)` plus the amendments,
decisions, and user verdicts already in `04_impl.md`.
Suggest only with STRONG evidence - at least one of: repeated occurrence,
a costly failure or rework, an explicit user correction or preference,
documentation contradicted by the code/evidence,
or a pattern proved by a passing check and reviewer approval.
Weak, one-off, or mechanical observations are not suggested;
if nothing meets the bar, say so in chat ("no persistence candidates meet the
strong-evidence bar"), write nothing to `04_impl.md`, and stop.
Targets:

- **Workflow itself** (this workflow's skills, agents, prompts, or README):
  report only - give the user the exact suggested patch text or issue text to
  apply in the workflow repo.
  Never edit workflow files for a persistence suggestion yourself.
  (This is a prompt-level rule in both harnesses — no permission enforces it.)
- **Project skill, `AGENTS.md` or Architecture Documentation**:
  only on the user's explicit acceptance of that specific suggestion,
  add a normal follow-up task via the amendment path
  (new `03_plan_T<k>_<slug>.md` + Timeline row + item-state row,
  logged in `## Plan amendments`) and run it like any task.
  Its completion returns to an all-DONE final report, offer included.
  If an accepted suggestion creates a decision clearing the architectural bar,
  it uses the D8 path (NEEDS_USER with the draft text;
  ADR-only commit before dependent work, or D8's non-git local-file branch) -
  never a silently created ADR.

A suggestion the user declines is not recorded in `04_impl.md`
and is not re-proposed later unless new evidence changes the case;
the two-sentence offer itself still repeats at every all-DONE final report
(with the just-completed-reflection acknowledgement exception in State rules).
Never create a task, or edit a skill or `AGENTS.md`,
for a suggestion the user has not explicitly accepted -
an accepted suggestion is documented only as the follow-up task's own amendment
entry and commit, never as an offer record.
