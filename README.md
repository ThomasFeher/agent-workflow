# Shared multi-agent setup (Pi + OpenCode)

All-text, no binaries, **stock harnesses only** (Pi uses its unmodified example
subagent extension).
Portable: copy/symlink the whole tree to `~/.agents` and run `./install.sh`.

```
~/.agents/
├── install.sh                     # wires the tree into Pi + OpenCode (symlinks, idempotent; --project DIR renders Pi model shadows; --list-models lists models + shows/validates pins)
├── agent-models.example.json      # Pi per-agent model pins example - copy to ~/.agents/agent-models.json (see Per-agent models)
├── agent-models.opencode.example.jsonc # OpenCode per-agent model pins example, all six agents - copy the agents block into opencode.jsonc
├── agents/                        # canonical agent definitions
│   ├── specifier.md               # OpenCode Phase-0 PRIMARY (/spec): bounded initial scan via scouts, targeted research (owns 01_research.md) interleaved with frontier-round grill interviews, writes glossary inline, writes 00_spec.md (provisional v0)
│   ├── planner.md                 # OpenCode Phase-1 PRIMARY (/plan, two parts): Part A unattended residual research gap-fill + draft plan + 02_decisions.md queue, stops at gate; Part B validates answers, freezes spec, finalizes 03_plan.md + task/prototype files
│   ├── orchestrator.md            # OpenCode Phase-2 PRIMARY (/implement): dev/reviewer/scout for planned work, writes 04_impl.md + logged plan amendments, pauses in USER_REVIEW at checkpoints; Step-0 trivial no-plan edits done directly (self-verified, committed)
│   ├── scout.md                   # subagent (both harnesses): the ONLY gatherer - files, git, web; facts only, cited
│   ├── developer.md               # subagent (both): single writer for planned work, self-verifies, handoff contract
│   └── reviewer.md                # subagent (both): clean-context gate, findings table, never edits
├── skills/spec/SKILL.md           # Phase-0 protocol (bounded scan → targeted research + frontier-round grill → provisional spec; glossary resolution)
├── skills/plan/SKILL.md           # Phase-1 protocol (unattended residual gap-fill + draft plan, canonical 02_decisions.md gate queue, fail-closed validation, spec freeze, finalization)
├── skills/implement/SKILL.md      # Phase-2 protocol (executor + USER_REVIEW checkpoints)
├── workflows/plan-scouts.js       # optional durable-subagents scout workflow; configurable concurrency
├── pi-prompts/                    # /spec /plan /implement - thin wrappers loading the skills
└── opencode-commands/             # /spec (agent: specifier) /plan (agent: planner) /implement (agent: orchestrator) /review ...
```

## Workflow (three phases; two unconditional user interactions + optional barriers)

Phase 0 (spec) and Phase 1 Part B (the plan gate) are the only unconditional
user interactions.
`/plan` Part A runs unattended between them.
During implementation, the optional prototype/review barriers chosen at the gate
pause for user verdicts exactly as before — scheduled, opted into at the gate,
never surprise questions.
Each phase runs in a fresh session for context hygiene;
the plan directory carries all state across boundaries,
and `/plan` Part B resumes from that persisted state (live session
or new session — the directory is the resume point).

1. SPEC session: `/spec <task>` (or `/skill:spec`).
   FIRST a bounded initial scan through scout subagents (touchpoints,
   existing capability, hard constraints, vocabulary, blockers,
   existing glossary —
   only what makes the interview informed), THEN targeted research
   interleaved with frontier-round grill interviews:
   each round asks the whole currently-decidable frontier
   (options + recommendation), facts are gathered by scouts between
   rounds into `01_research.md` (specifier-owned, `status: ready`
   at settle), and terminology is sharpened against the project
   glossary — its location resolved from root `AGENTS.md`/`CLAUDE.md`
   (asked once if unconfigured; the location is never recorded
   in the spec), confirmed terms written inline.
   Writes the plan directory `.agents/plans/<YYYY-MM-DD>_<short-slug>/` with
   `00_spec.md` (`status: provisional`, v0: request verbatim,
   goal/desired behavior/acceptance direction/non-goals from the user,
   constraints/tradeoff priorities, cited scan findings,
   vocabulary snapshot, remaining open assumptions, handoff)
   and `01_research.md`.
   In OpenCode this runs as the **specifier primary** (`agents/specifier.md`,
   enforced: no source read/glob/grep/web/shell;
   read allowed under `.agents/plans/` plus root `AGENTS.md`/`CLAUDE.md`;
   glob only under `.agents/plans/`;
   edit allowed everywhere — the protocol, not the permission,
   limits writes to the spec, research, glossary, and the one-line
   glossary-location record; may dispatch `scout` only;
   loads the spec skill via the skill tool).
   In Pi this is a prompt/skill flow (no Pi primary agent);
   Pi loads only scout/developer/reviewer as subagents.
   Trivial one-line edits skip the ceremony:
   the specifier only *offers* direct execution
   (its protocol bars source edits in this session) —
   execution happens in a later session via the implement skill's Step 0 trivial
   direct path or a default agent session.
2. PLANNING session, Part A (unattended):
   `/plan <dir|00_spec.md>` (or `/skill:plan`;
   no argument = the single directory whose Part A is missing/interrupted,
   or a gate-pending directory for Part B).
   The planner gap-fills the specifier's `01_research.md`:
   residual, decomposition-level questions are gathered ONLY through
   scout subagents into a `## Plan gap-fill` section
   (facts only, gaps/`UNVERIFIED`);
   a `drafting|blocked` research file routes back to `/spec`,
   and a missing one (legacy plan dir) gets the full targeted research.
   Then drafts the plan unattended: `03_plan.md` (required
   `## At a glance` impact summary + global context + the `## Timeline` -
   task rows plus proposed prototype/review rows interleaved in execution
   order - + planning Findings log + draft Decision log + Coverage check +
   `Plan status: draft`) plus one self-contained `03_plan_T<n>_<slug>.md` per
   task and optional draft `03_plan_P<n>_<slug>.md` prototype briefs.
   **Every material decision is queued,
   not asked and not assumed** (the autonomy envelope starts EMPTY —
   hand everything to the user; tune later from the decision log):
   spec amendments forced by research, design forks, scope,
   checkpoint proposals, dependency/breaking choices,
   taste calls go into `02_decisions.md` as `D<n>` entries with options +
   recommendation + affected tasks; dependent tasks are marked provisional.
   The planner **never creates the plan directory** (spec owns naming),
   writes in as many small writes as it needs, persists the draft + queue,
   and STOPs at the gate.
   In OpenCode runs as the **planner primary** (`agents/planner.md`, enforced:
   no source read/glob/grep/web/shell;
   read/glob allowed only under `.agents/plans/`;
   edit only under `.agents/plans/`; may dispatch `scout` only).
   In Pi the prompt/skill flow.
3. PLANNING session, Part B (the gate; when the user resumes):
   re-run `/plan <dir>`.
   The planner validates `02_decisions.md` fail-closed
   (open/ambiguous/contradictory = do not finalize;
   the queue is updated and either clarified interactively in this sitting
   or returned awaiting-user).
   Hybrid answering: the user may edit `02_decisions.md` offline and resume,
   or walk the queue interactively — each answer is written into the file
   immediately, and **the file is canonical**.
   Answers that open factual gaps trigger unattended scout loops;
   a new material decision appends a `D<n>` and re-gates.
   When the queue is empty, the planner freezes `00_spec.md` (`status: frozen`,
   gate amendments recorded, gate-resolved terms merged into its
   `## Vocabulary` snapshot), sets `02_decisions.md` `status: resolved`,
   keeps only gate-accepted checkpoints (rejected draft prototypes are deleted),
   finalizes the Decision log from the queue,
   classifies every resolved `D<n>`'s durable home
   (`ADR: <slug>` | `code comment` | `spec only`)
   and writes `05_adr_<slug>.md` drafts for ADR-homed decisions,
   and marks `03_plan.md` `Plan status: ready` with handoff ready.
   No session break is required between spec→plan-A→gate→plan-B beyond what the
   user chooses; the directory is always the resume point.
4. IMPLEMENTING session: `/implement <dir|03_plan.md>` (or `/skill:implement`),
   empty = the single planned directory.
   First, Step 0 of the implement skill:
   a trivial single-edit request with **no plan file** (free-text argument,
   one existing file, one obvious hunk,
   one self-runnable check) is done directly by the executor — no subagents,
   no plan docs, self-verified and committed; the criteria fail closed,
   so anything doubtful falls through to the normal gate.
   Planned tasks always run developer -> reviewer, however small.
   The executor gates the directory as a complete `detailed-v4` plan
   (frozen spec, resolved decisions), **creates `04_impl.md` there itself**,
   and per task dispatches the overview's global context + **that one task
   file** verbatim to developer -> reviewer (fresh context), **max 5 cycles**;
   5th failing cycle -> user decides (cycle/revise/skip/abort);
   DONE only on reviewer APPROVE, plus user approval at a checkpoint —
   the executor flips that row to DONE in the local `04_impl.md` before
   committing (the ledger is local-only; task commits carry code only,
   no trailing state-only commit), plus `squash!` fixup commits for amendments
   to already-committed items, autosquashed at the all-DONE final report before
   reporting (see ## Plan amendments).
   Before Task 1 the executor makes the ONE promotion commit
   (durable spec copy + any ADRs — see Durable residue below);
   the plan directory itself is never committed.
   Prototype checkpoints run before their target task;
   at a prototype or a `kind: review` barrier the executor stops in
   `USER_REVIEW` **before committing**, gives the user a test packet,
   and resumes only after the user's verdict (approve/changes/reject/re-plan).
   If the developer reports the task is **OVERSIZED** (estimate too low),
   it checkpoints the smallest coherent verified slice, stops,
   and hands back a proposed split; the orchestrator amends the task file + adds
   follow-up task files, reviews/commits the verified slice,
   then continues (never commits a half-broken state).
   At every all-DONE final report it repeats a two-sentence opt-in offer to
   reflect on persistence candidates (workflow, project skill, or `AGENTS.md`;
   acknowledging instead without re-asking when a reflection was just completed
   in this session and no new amendment or follow-up has occurred since) —
   only on an explicit yes, and only when the implementation is considered
   successfully finished — never recorded in `04_impl.md` (chat-only; an
   accepted candidate is documented as its follow-up task's amendment entry
   and commit); mid-run it only collects candidate evidence silently.
   In OpenCode runs as the **orchestrator primary** (`agents/orchestrator.md`:
   edit allowed everywhere — the Step 0 trivial exception is prompt-level;
   hard deny only on `00_spec.md` + `01_research.md` + `02_decisions.md` —
   dispatches developer/reviewer/scout for planned work).
   In Pi the stock main session + skill (prompt-level only, same Step 0 rule).
   Legacy/single-file/pre-spec plans (including `detailed-v2`) are rejected with
   a re-plan instruction, never partially parsed.

## Durable residue: specs, ADRs, ignored plan docs

Plan directories are local scratch: `/spec` creates
`.agents/plans/.gitignore` (create-only, exactly `*` then `!.gitignore`;
the `/implement` pre-flight re-ensures it as a backup for pre-change plans),
so every `.agents/plans/<dir>/` is self-ignored — created,
used as the resume/context barrier during the run
(the frozen `00_spec.md`/`01_research.md`/`02_decisions.md` are never edited
after the gate, while `03_plan*`/`04_impl.md`/`05_adr_*` drafts are the mutable
local state), and left on disk when finished,
never committed and with no cleanup/archive step.
What must survive merge is promoted instead,
in ONE promotion commit the executor makes before Task 1:
the frozen spec's `## Vocabulary` snapshot synced into the resolved
glossary file (location from the project agent instructions, asked
once if unconfigured and the snapshot is non-empty; same commit,
conflicting definitions stop for the user),
a durable copy of the frozen `00_spec.md`
(with a `Promoted-from:` provenance line referencing the plan dir on the copy
only; the frozen original stays local) plus final ADRs numbered
`NNNN-<slug>.md` (draft body + a source line naming the plan dir
and its `D<n>` — or, for a mid-run ADR,
its `04_impl.md` amendment ref) into the project's ADR dir,
that commit also staging `.agents/plans/.gitignore` itself whenever it is newly
created or still untracked (`docs/adr/`, `docs/architecture/decisions/`,
or `.agents/adr/` when one already holds `NNNN-*.md`, else `docs/adr/`;
a draft's optional `supersedes` deletes the old ADR in the same commit).
Non-architectural design decisions need no file:
their durable home is a normal code comment at the decision site
(or the promoted spec itself) — never a commit message.

Where the spec copy lives is a per-repo USER decision,
resolved once at `/implement` pre-flight and recorded
(path + source) in the `04_impl.md` header:
an explicit line in the project agent instructions wins,
e.g. `Frozen workflow specs live in docs/specs/.`;
otherwise the executor asks once, presenting any existing repo convention as the
proposal (and, after the answer, offers — exact line shown first,
append only on an explicit yes, `AGENTS.md` created if none —
to record it there).
The resolved dir must not be under `.agents/plans/` and must not be gitignored
(`git check-ignore`); if that guard fails, re-ask with an explanation —
never force-add.

An ADR is offered only at the Matt Pocock bar —
hard to reverse AND surprising without context AND a real trade-off (all three).
`/plan` Part B classifies every resolved `D<n>` by durable home
(`ADR: <slug>` | `code comment` | `spec only`)
and writes an `05_adr_<slug>.md` draft per ADR-homed decision;
legacy ready plans without classification get their homes derived at
`/implement` pre-flight, with the ADR list cleared by the user and no draft
files written before that clearance.
One-time migration: a project with tracked plan paths under
`.agents/plans/` (other than `.agents/plans/.gitignore` alone,
which never triggers it) gets, at its next `/implement` pre-flight,
ONE consolidated proposal before which no durable copies, untracking,
or ADR drafts for any plan are written —
current-plan local scratch (`04_impl.md`,
the `.gitignore` ensure) excepted and kept even on no — covering:
untrack every tracked plan dir (except the `.gitignore`);
a durable spec copy per frozen spec;
ADRs from drafts or derived per the bar (drafts written only after clearance,
other-dir drafts only inside the confirmed commit);
provisional-only dirs untrack-only.
On yes, a single commit untracks (`git rm --cached`, never the `.gitignore`) and
lands all durable files (plus the `.gitignore` if untracked),
the current plan's promotion folded in; on no,
the run stops with manual-migration instructions (never untrack silently).

## Hand-over documents

State lives in a plan DIRECTORY **`.agents/plans/<YYYY-MM-DD>_<short-slug>/`**
(project root `.agents/plans/`), one directory per task,
e.g. `.agents/plans/2025-11-03_drop-legacy-shim/`.
The number prefix is the freeze/consumption order: `00` spec, `01` research,
`02` decisions, `03` plan docs, `04` implementation state, `05` ADR drafts.

- **`00_spec.md`** - written by the SPECIFIER:
  minimal OKF frontmatter (`type: spec`, `title`, `status: provisional`),
  the user's request VERBATIM, Goal / Desired behavior / Acceptance direction /
  Non-goals (only as the user stated them, else explicit "not stated"),
  Constraints & tradeoff priorities, the bounded initial scan (cited scout
  facts), a `## Vocabulary` snapshot (definitions of terms resolved
  in this spec; never the glossary's location — that lives only in
  the project agent instructions), remaining Open assumptions,
  Clarifications (user answers verbatim), and `## Handoff`.
  The planner freezes it at the plan gate (`status: frozen`,
  `## Gate amendments` from `02_decisions.md`); **never edited afterwards**.
  At `/implement` pre-flight a durable copy is promoted into the repo's specs
  dir (provenance line on the copy only);
  the frozen original stays local in the self-ignored plan dir.
- **`01_research.md`** - written by the SPECIFIER (targeted research
  interleaved with the grill rounds; legacy plan dirs: written by the
  planner in Part A1 instead):
  `Spec:` link to `00_spec.md`; `## Questions asked` (incl. scan-seed carried
  over, not re-asked), `## Findings` (each `[scout] fact - source`),
  `## Gaps / UNVERIFIED` (each with what would verify it), and `## Handoff`.
  Facts only - no decisions, no plan.
  Minimal OKF frontmatter (`type: research`, `status: drafting|ready|blocked`).
  The planner appends residual findings as `## Plan gap-fill` before the
  gate; after the freeze it is never edited again.
- **`02_decisions.md`** - the gate queue and canonical decision record,
  written by the PLANNER (Part A2 draft, Part B resolved):
  `status: awaiting-user` while open, `status: resolved` once validated.
  Each `D<n>` entry: kind (spec-amendment/design/scope/checkpoint/preference),
  Question, Context (research/spec refs), Options with consequences,
  Recommendation, Affects, Durable home (filled at the gate: `ADR: <slug>` |
  `code comment` | `spec only` — ADR only at the hard-to-reverse + surprising +
  real-trade-off bar, with an `05_adr_<slug>.md` draft), Status, Answer,
  Rationale.
  The user edits it offline or answers interactively
  (answers are written into the file immediately; the file wins on conflict).
  Fail-closed: any open/ambiguous entry blocks finalization.
  Minimal OKF frontmatter (`type: decisions-gate`).
- **`03_plan.md`** - written by the PLANNER (draft in Part A2, finalized in Part
  B): `Spec:` / `Research:` / `Decisions:` pointers, `Date:`, `Goal:`,
  `Plan format: detailed-v4`, `Plan status: draft | ready`;
  the required `## At a glance` impact summary (user-facing changes;
  architectural changes including breaking, dependency, and data/schema changes;
  estimated LOC range/size; user interactions with the longest unattended
  stretch; optional Risks/Prerequisites blocks only when material);
  `## Context (applies to every task)`;
  `## Timeline`
  (`id | kind (task|prototype|review) | title | depends on | files | success check / user test | size | notes`,
  rows in execution order, title cell linking the task/prototype file;
  the only schedule); `## Findings log (planning)`;
  `## Decision log (planning)` (finalized from `02_decisions.md`,
  with each decision's durable home); `## Coverage check`; `## Handoff`.
  Minimal OKF frontmatter (`type: plan-overview`).
  The overview never contains the task or prototype briefs:
  task files are named `03_plan_T<n>_<slug>.md`
  and prototype files `03_plan_P<n>_<slug>.md`,
  so `03_plan.md` itself sorts first (`.` before `_`).
- **`03_plan_T<n>_<slug>.md`** - one self-contained task brief per task:
  minimal OKF frontmatter (`type: plan-task`, `id`),
  a `Plan: [03_plan.md](./03_plan.md)` pointer, then current state,
  already-done notes, files, interfaces, implementation brief, pinned decisions,
  edge cases, tests, success check, review focus, out of scope,
  and `**Provisional until:**` when a checkpoint (drafts:
  also an open decision) may change it.
  Dispatched verbatim to developer/reviewer together with the overview's global
  context.
- **`03_plan_P<n>_<slug>.md`** - optional prototype brief, never a task;
  it appears in `## Timeline` only as its `kind: prototype` row:
  minimal OKF frontmatter (`type: plan-prototype`, `id: P<n>`),
  a `Plan: [03_plan.md](./03_plan.md)` pointer, then `Runs before`,
  hypothesis/risk tested, vertical slice, deliberately rough scope, files,
  interfaces, implementation brief, user test script, success check,
  review focus, post-review options, out of scope.
  Linked from exactly one prototype Timeline row
  and always ends in a user review barrier.
- **`04_impl.md`** - created by the ORCHESTRATOR in the phase-2 session:
  minimal OKF frontmatter (`type: plan-implementation-state`),
  then `Plan: ./03_plan.md` pointer, `Plan format: detailed-v4`,
  `VCS:` line (`branch`, `base` HEAD sha, `specs:` durable dir + source,
  `promotion:` sha / `already promoted` / migration note /
  `none (not a git repo)`), `## Item state` table (status
  TODO/DOING/REVIEW/USER_REVIEW/DONE/BLOCKED + cycle counts + optional
  `dsa` refs — no sha column: a task's sha is found via
  `git log --grep='T<n>'` (a fixup-squashed target keeps its subject,
  so this still finds it post-squash),
  and pre-existing ledgers keep any historical column since settled entries are
  never rewritten; includes `P<n>` prototype rows),
  `## Findings log (implementation)`, `## Decision log (implementation)`,
  `## Plan amendments`, `## User review log (implementation)` (only used at
  checkpoints; may stay empty).
  Append-only logs; settled entries never rewritten.
  `C<n>` amendment entries each carry a disposition
  (`folded-into-T<k>` | `fixup-of-T<k>` | `separate-T<k>`).
  The ledger itself is local-only, inside the self-ignored plan dir.
- **`05_adr_<slug>.md`** - ADR draft, one per ADR-homed decision (minimal OKF
  frontmatter `type: adr-draft`, `title`, `source: D<n>`,
  optional `supersedes: NNNN`; body: title + 1-3 sentences + optional Considered
  options / Consequences), written by the PLANNER at the plan gate (legacy
  plans: derived by the orchestrator at `/implement` pre-flight with user
  clearance).
  Local scratch like the rest of the plan dir;
  at promotion the executor numbers it `NNNN-<slug>.md` into the ADR dir with a
  source line added (and deletes a superseded ADR in the same commit when
  `supersedes` is set).

Frontmatter is **minimal OKF**: every plan doc carries a non-empty `type` (and
`title`), and documents link to each other with ordinary relative Markdown links
(`./00_spec.md`, `./03_plan_T1_<slug>.md`, `./03_plan_P1_<slug>.md`).
No bundle conformance, no `index.md`/`log.md` machinery.

## Timeline checkpoints (optional prototypes and review barriers)

A `detailed-v4` plan MAY add checkpoints to prevent heavy implementation from
being wasted on a misunderstanding.
Checkpoints are rows in the single `## Timeline` table in `03_plan.md`,
interleaved with the task rows in execution order -
the Timeline is the only schedule.
Checkpoint proposals are decided at the plan gate
(queue entries in `02_decisions.md`);
accepted barriers then behave exactly as before during implementation:

- **Prototype** (`kind: prototype`, `P<n>`):
  a separate `03_plan_P<n>_<slug>.md` brief and a runnable vertical slice.
  It is not a task and appears only as its Timeline row,
  immediately before its target task (`Runs before` agrees with the placement),
  and **always** ends in a user review barrier.
  It is deliberately rough; production hardening is out of scope.
- **Review barrier** (`kind: review`, `R<n>`):
  a Timeline row immediately after its anchored task row
  (`depends on` names that task), with no file, no dispatch,
  and no `04_impl.md` Item-state row.
  Execution pauses after that task's internal reviewer approves, before commit.

At a prototype or review barrier the orchestrator sets the item to
`USER_REVIEW`, leaves the change **uncommitted**,
appends a review packet (change, exact run command, expected observable,
provisional tasks) to `## User review log (implementation)`, and stops.
The user then tests and gives a verdict:

- **approved** -> append the verdict, flip DONE in the local ledger,
  commit (the item's `## Done` paths only), continue;
- **changes** -> developer follow-up with the user's feedback verbatim,
  then reviewer, back to `USER_REVIEW` (counts toward the max 5 cycles);
- **rejected** -> the user decides discard/keep/re-plan;
  the orchestrator never reverts on its own;
- **re-plan** -> stop and re-enter `/spec` for a materially different goal (it
  handles directory naming/reuse); do not continue.

After user feedback the orchestrator may re-cut later provisional tasks
vertically through the logged amendment path.
Plans without checkpoints have a Timeline of task rows only.

## Plan amendments

Plans are not immutable: the orchestrator MAY amend `03_plan.md` /
`03_plan_T<n>_<slug>.md` / `03_plan_P<n>_<slug>.md` when review, a checkpoint,
or the code reveals a fact that is missing or contradicts the plan.
Every amendment appends a **`## Plan amendments`** block to `04_impl.md`
(`### C<n> - T<k>|<P<k>>: what changed, why, source, decider`),
the affected task/prototype file keeps being the single source for its brief,
and follow-up tasks are added as new `03_plan_T<k>_<slug>.md` files + Timeline
rows + item-state rows.
After a checkpoint, user feedback may trigger a vertical re-cut of later
provisional tasks through the same path.
`00_spec.md`, `01_research.md`, and `02_decisions.md` are never edited after the
gate freeze.
A materially different goal is a full re-plan: re-enter `/spec` —
no new directory is created just to revise a plan.
Mid-run, if evidence creates a decision clearing the architectural bar (hard to
reverse + surprising without context + real trade-off),
the orchestrator stops dependent dispatch,
presents an `05_adr_<slug>.md` draft as NEEDS_USER,
and on yes commits the numbered ADR alone before dependent work (or,
with no git, writes it locally uncommitted) —
never silently creating an ADR (on no,
the decision's home drops to a code comment / spec only).

Every amendment's `C<n>` entry records its disposition
(canonical criteria in the implement skill):
`folded-into-T<k>` when it lands before the affected item is committed
(no commit at amendment time); `fixup-of-T<k>` when it purely corrects/completes
one task/prototype already committed in this run (same deliverable
and success check, passable without later commits) —
committed as a `squash!` commit after reviewer approval
(plus the user verdict at a checkpoint)
and autosquashed into its target at the all-DONE final report,
before that report; `separate-T<k>` for anything else (new scope/files/check,
depends on later commits, ineligible target, or doubtful —
doubtful always defaults to separate, no asking),
landing as a follow-up task with its own commit,
as OVERSIZED splits and persistence follow-ups already do.
Promotion, migration, mid-run D8 ADR, remote-reachable (pushed), Step 0 trivial,
and pre-run commits are never fixup targets;
a target pushed mid-run has its fixup left unsquashed and reported prominently,
while an autosquash conflict aborts the rebase and stops to ask the user
(the workflow never pushes or force-pushes).

## Durable-subagents (optional, Pi)

When `pi-durable-subagents` is installed,
the skills prefer durable dispatch/resume:
- **Spec/Plan**: `workflows/plan-scouts.js` can run scouts via durable
  `runs.run`; use it for the spec's initial scan and for plan
  targeted-research/gap-filling scouts.
  `install.sh` symlinks it to the canonical absolute path
  `~/.agents/workflows/plan-scouts.js` that the Pi prompts/skills pass
  as `workflow:` (durable-subagents resolves that argument against the
  project cwd, with no `~` expansion or search path);
  if the file is missing or fails to load, the skills fall back once
  to normal durable-subagents scout dispatch for the rest of the run
  instead of searching for it or retrying.
- **Implement**: orchestrator dispatches developer and reviewer as separate
  durable runs, keeps reviewer fresh-context,
  and on REQUEST_CHANGES sends `kind:"follow-up"` to the same developer
  run/session.
  The `dsa` column in `04_impl.md` tracks latest run refs for reconciliation.
- **Concurrency (DSA v1.8.0+)**: set `maxRunning` (host-wide concurrent agent
  calls; command calls excluded) and/or `maxWipPerOrigin` in durable-subagents
  `config.json` (e.g. `~/.pi/durable-subagents/config.json`) to limit
  parallelism.
  Set `maxRunning: 1` to run agent subagents one at a time on that machine.
  Let dsa schedule/queue; avoid skill-level env workarounds like
  `PI_MAX_PARALLEL_SUBAGENTS`.
- **Pause/resume**: use `drain`/`stop-all` to pause and
  `pi-durable-subagents resume [wid]` (or `/subagents` resume) to continue;
  do not use final `stop` for a resumable pause.
  `pi --continue` restores the Pi conversation
  but does not resume durable runs by itself.
  The plan gate needs no durable run: the persisted `02_decisions.md` + draft
  plan files are the resume point.
- **Fallback**: if durable-subagents is not installed, or on OpenCode,
  workflows/skills use normal subagent dispatch behavior.

Phases stay decoupled: spec produces the intent and the spec-level facts,
the gate the decisions, planning the plan, implementation the state;
the plan directory is the hand-over.

## Task sizing

No fixed task count: the right number is whatever makes each task implementable
from its brief alone.
One deliverable, one success-check gate (one test cycle),
and one fresh-reviewer gate per task.
Budget: target 10-20% of a fresh context window (30% cap), usually 1-5 files,
a 600-1,200-token brief (1,600 cap),
and ~150 changed production LOC as a warning signal rather than a hard rule.
Combine tasks that are too small to stand alone
or share one test/reviewer verdict; split tasks with independent success checks,
more than 5 files, two independently reviewable concerns,
or a brief over the cap.
A medium-sized model must be able to implement each task from its brief without
a clarifying question.
Prototype briefs use the same budget;
their deliverable is a testable vertical slice, not production hardening.
See the plan skill for the full right-sizing protocol.
Only `detailed-v4` plans are supported;
legacy (including `detailed-v2` and `detailed-v3`) plans must be re-planned via
`/spec` then `/plan`.

## Wiring (done automatically by ./install.sh)

- Pi: `~/.pi/agent/agents/` = real dir with symlinked subagent files
  (`scout.md`, `developer.md`, `reviewer.md` only;
  `specifier.md`/`planner.md`/`orchestrator.md` are OpenCode primaries
  and are not exposed to Pi) — except agents pinned in
  `~/.agents/agent-models.json`, which are rendered real files with
  `model:` injected (see Per-agent models);
  **stock** subagent extension symlinked from pi's installed examples
  (`$(npm root)/pi/packages/coding-agent/examples/extensions/subagent/`);
  prompt templates from `<repo>/pi-prompts/`.
- OpenCode: `~/.config/opencode/agents/` = real dir with symlinked agent files
  (including the `specifier`, `planner` and `orchestrator` primaries);
  commands symlinked from `<repo>/opencode-commands/`;
  skills read natively from `~/.agents/skills`.
- Skills: each `<repo>/skills/<name>/` is symlinked into
  `~/.agents/skills/<name>` (per-directory links,
  so an existing `~/.agents` holding other skills is fine).
  Both harnesses follow symlinked skill directories.
- Workflows: optional durable-subagents workflow scripts live in
  `<repo>/workflows/` and are symlinked by `./install.sh` into
  `~/.agents/workflows/` — the canonical absolute location
  (`~/.agents/workflows/plan-scouts.js`) the Pi prompts/skills pass
  to durable-subagents' `workflow:` argument.
  `workflows/plan-scouts.js` runs spec-scan
  and plan-research scouts via `runs.run`;
  it can optionally accept `args.maxParallel`,
  but prefer durable-subagents config (`maxRunning` / `maxWipPerOrigin`) for
  host-wide concurrency control.
  This is a durable-subagents-only optimization;
  Pi without durable-subagents and OpenCode use their normal dispatch,
  and Pi with durable-subagents falls back to that same normal dispatch
  (once, without searching or retrying) if the installed workflow file
  is missing or fails to load.
- All three skills set `disable-model-invocation: true`,
  so they are NOT advertised in the system prompt
  and the model will never auto-load them: the entry points are the `/spec`,
  `/plan` and `/implement` prompt templates (Pi) / commands (OpenCode);
  `/skill:spec <task>`, `/skill:plan <dir>`,
  `/skill:implement <dir>` also work directly in Pi.
  Re-running `/plan` on a gate-pending directory is Part B (validate answers,
  freeze spec, finalize plan).

## Frontmatter compatibility

Superset format: Pi reads `name`, `description`, `model` and ignores the rest;
OpenCode reads `description`, `mode`, `model`,
`permissions` and ignores unknown keys (`name`, `skills`).
Do NOT add a `tools:` key — OpenCode V2 treats it as a deprecated V1 map and
silently skips the agent when it's a string.
Pi ignores `permissions:` (stock extension) —
Pi enforcement is prompt-level only; OpenCode enforces natively.
`model:` omitted in the canonical files -> inherit session model;
per-user pins live outside them, per harness (see Per-agent models below).
**Permission order matters:** OpenCode V2 is last-match-wins,
so broad rules come *before* specific exceptions
(e.g. `subagent * → deny` before `subagent scout → allow`) —
reversing them silently denies the intended allow,
which is exactly how scout dispatch broke for the primaries.

## Per-agent models

Canonical `agents/*.md` never pin a model (inherit).
Pins are user-owned config layered global → project;
all six agents are pinnable (Pi has no primaries,
so `pi` pins for `specifier`/`planner`/`orchestrator` are ignored).
Provider/model strings differ per harness.

- **OpenCode (native, no install step):** set `agents.<id>.model` in
  `~/.config/opencode/opencode.jsonc` (global)
  or `<project>/.opencode/opencode.jsonc` (project — wins over global).
  The entry merges over the Markdown agent file
  (IDs must match the frontmatter `name:`); config reloads live, no restart.
  Format is `provider/model` with an optional `#variant`,
  e.g. `"agents": { "scout": { "model": "anthropic/claude-sonnet-5-5#medium" } }`.
- **Pi (rendered by `install.sh`):** copy `agent-models.example.json` to
  `~/.agents/agent-models.json` (global) and/or
  `<project>/.pi/agent-models.json` (project),
  set each agent's `pi` model (`provider/id`, optional `:thinking`),
  then re-run `./install.sh` (global) or `./install.sh --project <dir>`
  (project).
  Pinned agents become real files with `model:` injected into a copy of the
  canonical file — installed copies are generated, do not hand-edit them;
  unpinned agents stay symlinks.
  Project shadows under `<project>/.pi/agents/` replace the global agent by name
  (stock dispatch uses `agentScope: "both"`;
  trusted projects skip the confirmation prompt);
  re-run `--project` after canonical prompt updates so shadows don't go stale.
  Removing a pin and re-running restores the symlink
  (global) / removes the shadow (project).
  `agent-models.json` is gitignored in this repo for the
  repo-is-`~/.agents` layout; in target projects,
  commit `.pi/agent-models.json` or ignore it as you prefer.
  Requires `jq` or `python3` to read the pin file
  (otherwise pins are ignored with a warning and agents stay symlinked).

**Finding available models:** `opencode models` lists every `provider/model` ID
(filter: `opencode models | grep '^anthropic/'`);
`pi --list-models [search]` lists Pi models with context/thinking columns
(fuzzy search, e.g. `pi --list-models sonnet`).
`./install.sh --list-models [--project DIR] [search]` does both
(the optional `search` filters the model lists only —
substring match on the `provider/model` line for OpenCode,
forwarded to `pi --list-models`' fuzzy search for Pi;
effective pins are always shown in full
and validated against the unfiltered lists),
shows the effective pin per agent (OpenCode resolved for the project dir via
`opencode --standalone debug agents` — `--standalone` matters,
the background service resolves its own location;
Pi from the global+project pin files),
and validates every pin against the harness's model list,
exiting 1 on an unknown pin so typos are caught here instead of at dispatch
time.
`#variant` suffixes (OpenCode) and `:thinking` suffixes (Pi) are not validated —
only the base `provider/model` ID.
OpenCode's TUI `/models` command only switches the session model,
not per-agent pins.

**Example configurations (copy-paste,
replace only the model text):** `agent-models.opencode.example.jsonc` contains
the `agents` block for **all six agents** —
copy it into `~/.config/opencode/opencode.jsonc` (global)
or `<project>/.opencode/opencode.jsonc` (project),
replace each `"provider/model"` (adding `#variant` if you use one),
and delete agents you want to inherit.
`agent-models.example.json` is the Pi equivalent for the three agents Pi
installs (`scout`, `developer`, `reviewer`) —
copy it to `~/.agents/agent-models.json` (global)
or `<project>/.pi/agent-models.json` (project),
replace each `pi` model text (adding `:thinking` if you use one),
delete agents to inherit, then re-run `./install.sh` /
`./install.sh --project <dir>`.

Role enforcement (single source of truth = `permissions:` frontmatter,
enforced by OpenCode; Pi = prompt-level via skills —
and the orchestrator's Step 0 trivial exception is prompt-level in OpenCode too,
by design):
- **specifier** (OpenCode primary only): source read/glob/grep/web/shell denied;
  read allowed under `.agents/plans/` (resume its own spec) plus root
  `AGENTS.md`/`CLAUDE.md` (glossary location only), glob only under
  `.agents/plans/`; edit allowed everywhere — the per-repo glossary path
  cannot be allow-listed statically, so the write boundary (spec +
  research + glossary + one-line location record) is prompt-level,
  like the orchestrator's Step 0 exception;
  only `scout` subagent + `spec` skill allowed.
- **planner** (OpenCode primary only): source read/glob/grep/web/shell denied;
  read/glob allowed only under `.agents/plans/` (consume the spec handover
  and its own draft/gate files); edit only under
  `.agents/plans/` (`01_research.md` gap-fill appends, `02_decisions.md`,
  `03_plan.md` + `03_plan_T*.md` + optional `03_plan_P*.md` +
  `05_adr_<slug>.md` drafts, and the gate freeze of `00_spec.md` in Part B);
  only `scout` subagent + `plan` skill allowed.
  Part A never asks the user; the gate (Part B) is the only interactive part.
- **orchestrator** (OpenCode primary only):
  edit allowed `*` except hard deny on `.agents/plans/*/00_spec.md` +
  `01_research.md` + `02_decisions.md` (creates/updates `04_impl.md`;
  may amend `03_plan.md`/`03_plan_T*.md`/`03_plan_P*.md` with logged evidence;
  pauses in `USER_REVIEW`; resolves spec storage at VCS pre-flight and makes the
  promotion / migration / mid-run ADR commits plus amendment fixup commits,
  deferred-autosquashed at all-DONE (the one sanctioned history rewrite;
  never push/force-push), ledger local);
  for planned work source edits are by developer subagents only
  and the Step 0 trivial direct path (no plan file, single obvious edit,
  self-verified, committed by the orchestrator) is the sole exception —
  this boundary is **prompt-level in both harnesses**
  (Pi has no orchestrator primary and ignores `permissions:`;
  OpenCode no longer hard-enforces it with the edit deny);
  shell explicitly ALLOWED (it owns the git commit boundary);
  only developer/reviewer/scout subagents.
- **scout**: edit denied (the gatherer: files, git, web);
  subagent launching and asking the user denied
  (leaves report back to their caller).
- **reviewer**: edit denied (runs checks, never fixes);
  subagent launching and asking the user denied.
- **developer**: single writer for planned work (the orchestrator writes alone
  only on the Step 0 trivial direct path);
  subagent launching and asking the user denied.

Note: `~/.config/opencode/agents` must be a real directory containing symlinked
`.md` files — OpenCode does not follow a symlinked directory.
`~/.pi/agent/agents` is also a real directory containing only Pi subagent files
(`scout`, `developer`, `reviewer` — symlinks,
or rendered copies for agents pinned in `~/.agents/agent-models.json`).
`~/.agents/skills` follows symlinked skill directories.
`specifier.md`/`planner.md`/`orchestrator.md` are OpenCode primaries
and are intentionally not installed into Pi's agent dir.
`./install.sh` also removes stale pre-spec symlinks (`researcher.md`,
`research` command/prompt/skill) so renamed files do not linger in either
harness.

## Source formatting

This repository follows
[Semantic Line Breaks](https://github.com/sembr/specification).
Each sentence is on its own line in Markdown prose and in full-line comments.
A sentence longer than 80 characters wraps at a clause boundary
(punctuation such as `,` `;` `:`, or a spaced dash).
Wraps never fall inside a code span, link, autolink, or hyphenated word.
Continuation lines keep the Markdown block structure (list indentation
and the like), and never start a new block (a wrapped line must not reparse as a
list, blockquote, or heading).
Lines may exceed 80 characters only for an unbreakable span,
such as one long code span.
Frontmatter, fenced code and templates, tables, headings,
script code and string literals, and JSON data stay verbatim,
because breaking them would alter the rendered output or the data.
The point is diff-locality: editing one sentence touches one line,
not a reflowed paragraph.
