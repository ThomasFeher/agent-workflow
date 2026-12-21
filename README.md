# Shared multi-agent setup (Pi + OpenCode)

All-text, no binaries, **stock harnesses only** (Pi uses its unmodified example subagent extension). Portable: copy/symlink the whole tree to `~/.agents` and run `./install.sh`.

```
~/.agents/
├── install.sh                     # wires the tree into Pi + OpenCode (symlinks, idempotent)
├── agents/                        # canonical agent definitions
│   ├── researcher.md              # OpenCode Phase-0 PRIMARY (/research): scouts only, writes 00_task.md + 01_research.md
│   ├── planner.md                 # OpenCode Phase-1 PRIMARY (/plan): reads the research handover, scouts only for gaps, proposes prototypes/review barriers, writes 02_plan.md (led by the required At-a-glance impact summary) + task/prototype files
│   ├── orchestrator.md            # OpenCode Phase-2 PRIMARY (/implement): dev/reviewer/scout only, writes 03_impl.md + logged plan amendments, pauses in USER_REVIEW at checkpoints
│   ├── scout.md                   # subagent (both harnesses): the ONLY gatherer - files, git, web; facts only, cited
│   ├── developer.md               # subagent (both): single writer, self-verifies, handoff contract
│   └── reviewer.md                # subagent (both): clean-context gate, findings table, never edits
├── skills/research/SKILL.md       # Phase-0 protocol (task verbatim + cited research)
├── skills/plan/SKILL.md           # Phase-1 protocol (checkpoint assessment, required At-a-glance impact summary, right-sized tasks + detailed briefs)
├── skills/implement/SKILL.md      # Phase-2 protocol (executor + USER_REVIEW checkpoints)
├── workflows/plan-scouts.js       # optional durable-subagents scout workflow; configurable concurrency
├── pi-prompts/                    # /research /plan /implement - thin wrappers loading the skills
└── opencode-commands/             # /research (agent: researcher) /plan (agent: planner) /implement (agent: orchestrator) /review ...
```

## Workflow (three phases, three sessions, document hand-over)

Each phase runs in a fresh session. The phase's documents ARE the hand-over: `00_task.md`, `01_research.md` and `02_plan.md` end with a `## Handoff` block (`Status: ready | blocked`, `Next:`), and a phase refuses to start unless the previous phase left its hand-over `ready` (`03_impl.md` is the final state, not a hand-over).

1. RESEARCH session: `/research <task>` (or `/skill:research`). Writes the plan directory `.agents/plans/<YYYY-MM-DD>_<short-slug>/` with `00_task.md` (the user's request VERBATIM) and `01_research.md` (questions asked, cited scout findings, gaps/`UNVERIFIED`, handoff). Gathering happens ONLY through scout subagents. In OpenCode this runs as the **researcher primary** (`agents/researcher.md`, enforced: no source read/glob/grep/web/shell; read/glob allowed only under `.agents/plans/`; edit only under `.agents/plans/`; may dispatch `scout` only; loads the research skill via the skill tool). In Pi this is a prompt/skill flow (no Pi primary agent); Pi loads only scout/developer/reviewer as subagents. Trivial one-line edits skip the ceremony and go direct.
2. USER CLEARS/STARTS NEW SESSION (context hygiene; the plan DIRECTORY carries all state across the boundary).
3. PLANNING session: `/plan <dir|01_research.md>` (or `/skill:plan`; no argument = the single directory that has research but no plan). Consumes `00_task.md` + `01_research.md`, fills the remaining gaps through scouts, asks the user NEEDS_USER questions in place, and writes `02_plan.md` (required `## At a glance` impact summary + global context + task index + optional checkpoint schedule + planning Findings/Decision logs + Coverage check + handoff) plus one self-contained `02_T<n>_<slug>.md` per task in `detailed-v2` format. It also assesses whether a prototype or a mid-plan review barrier would prevent wasted implementation (ambiguous requirements, unproven integration, expensive downstream bets), proposes the useful ones to the user, and when accepted writes optional `02_proto_<slug>.md` prototype briefs plus a `## Checkpoints` schedule, marking affected later tasks provisional. **The planner never creates the plan directory** (research owns naming) and writes the plan in as many small writes as it needs - one giant tool call is never required. In OpenCode runs as the **planner primary** (`agents/planner.md`, enforced: no source read/glob/grep/web/shell; read/glob allowed only under `.agents/plans/` to consume the handover; edit only under `.agents/plans/**`; may dispatch `scout` only). In Pi the prompt/skill flow.
4. USER CLEARS/STARTS NEW SESSION (the plan directory is still the hand-over).
5. IMPLEMENTING session: `/implement <dir|02_plan.md>` (or `/skill:implement`), empty = the single planned directory. The executor gates the directory as a complete `detailed-v2` plan, **creates `03_impl.md` there itself**, and per task dispatches the overview's global context + **that one task file** verbatim to developer -> reviewer (fresh context), **max 5 cycles**; 5th failing cycle -> user decides (cycle/revise/skip/abort); DONE only on reviewer APPROVE, plus user approval at a checkpoint. Prototype checkpoints run before their target task; at a prototype or a `kind: review` barrier the executor stops in `USER_REVIEW` **before committing**, gives the user a test packet, and resumes only after the user's verdict (approve/changes/reject/re-plan). If the developer reports the task is **OVERSIZED** (estimate too low), it checkpoints the smallest coherent verified slice, stops, and hands back a proposed split; the orchestrator amends the task file + adds follow-up task files, reviews/commits the verified slice, then continues (never commits a half-broken state). At every all-DONE final report it repeats a two-sentence opt-in offer to reflect on persistence candidates (workflow, project skill, or `AGENTS.md`) — only on an explicit yes, and only when the implementation is considered successfully finished — recording each offer and answer in `03_impl.md`'s Decision log; mid-run it only collects candidate evidence silently. In OpenCode runs as the **orchestrator primary** (`agents/orchestrator.md`, enforced: edit only under `.agents/plans/`, dispatches developer/reviewer/scout). In Pi the stock main session + skill. Legacy/single-file plans are rejected with a re-plan instruction, never partially parsed.

## Hand-over documents

State lives in a plan DIRECTORY **`.agents/plans/<YYYY-MM-DD>_<short-slug>/`** (project root `.agents/plans/`), one directory per task, e.g. `.agents/plans/2025-11-03_drop-legacy-shim/`. The number prefix is the phase: `00` task, `01` research, `02` plan docs, `03` implementation state.

- **`00_task.md`** - written by the RESEARCHER from the user's request, VERBATIM under `# Task`, plus `## Clarifications` (only user answers to disambiguation questions) and goal/non-goals only if the user stated them. Minimal OKF frontmatter (`type: task`, `title`). **Never edited afterwards** - it is the user's words.
- **`01_research.md`** - written by the RESEARCHER: `Task:` link to `00_task.md`; `## Questions asked`, `## Findings` (each `[scout] fact - source`), `## Gaps / UNVERIFIED` (each with what would verify it), and `## Handoff`. Facts only - no decisions, no plan. Minimal OKF frontmatter (`type: research`). Planning input; later phases do not rewrite it.
- **`02_plan.md`** - written by the PLANNER: `Task:` / `Research:` pointers, `Date:`, `Goal:`, `Plan format: detailed-v2`; the required `## At a glance` impact summary (user-facing changes; architectural changes including breaking, dependency, and data/schema changes; estimated LOC range/size; user interactions with the longest unattended stretch; optional Risks/Prerequisites blocks only when material); `## Context (applies to every task)`; `## Task index` (`id | title | depends on | files | success check | size`, title cell linking the task file); optional `## Checkpoints` (prototype/review-barrier schedule: `id | kind | ref | position | user test | affects | decision`); `## Findings log (planning)`; `## Decision log (planning)`; `## Coverage check`; `## Handoff`. Minimal OKF frontmatter (`type: plan-overview`). The overview never contains the task or prototype briefs.
- **`02_T<n>_<slug>.md`** - one self-contained task brief per task: minimal OKF frontmatter (`type: plan-task`, `id`), a `Plan: [02_plan.md](./02_plan.md)` pointer, then current state, already-done notes, files, interfaces, implementation brief, pinned decisions, edge cases, tests, success check, review focus, out of scope, and `**Provisional until:**` when a checkpoint may change it. Dispatched verbatim to developer/reviewer together with the overview's global context.
- **`02_proto_<slug>.md`** - optional prototype brief, never a task and never in `## Task index`: minimal OKF frontmatter (`type: plan-prototype`, `id: P<n>`), a `Plan: [02_plan.md](./02_plan.md)` pointer, then `Runs before`, hypothesis/risk tested, vertical slice, deliberately rough scope, files, interfaces, implementation brief, user test script, success check, review focus, post-review options, out of scope. Linked from exactly one prototype checkpoint row and always ends in a user review barrier.
- **`03_impl.md`** - created by the ORCHESTRATOR in the phase-2 session: minimal OKF frontmatter (`type: plan-implementation-state`), then `Plan: ./02_plan.md` pointer, `Plan format: detailed-v2`, `VCS:` line (`branch`, `base` HEAD sha, `plan commit` sha), `## Item state` table (status TODO/DOING/REVIEW/USER_REVIEW/DONE/BLOCKED + cycle counts + commit sha + optional `dsa` refs; includes `P<n>` prototype rows), `## Findings log (implementation)`, `## Decision log (implementation)`, `## Plan amendments`, `## User review log (implementation)` (only used at checkpoints; may stay empty). Append-only logs; settled entries never rewritten.

Frontmatter is **minimal OKF**: every plan doc carries a non-empty `type` (and `title`), and documents link to each other with ordinary relative Markdown links (`./00_task.md`, `./02_T1_<slug>.md`, `./02_proto_<slug>.md`). No bundle conformance, no `index.md`/`log.md` machinery.

## Checkpoints (optional prototypes and review barriers)

A `detailed-v2` plan MAY add checkpoints to prevent heavy implementation from being wasted on a misunderstanding. The `## Checkpoints` table in `02_plan.md` is the only schedule:

- **Prototype** (`kind: prototype`): a separate `02_proto_<slug>.md` brief and a runnable vertical slice. It is not a task, is not listed in the task index, runs at `first` or `before T<n>`, and **always** ends in a user review barrier. It is deliberately rough; production hardening is out of scope.
- **Review barrier** (`kind: review`): references an existing task and runs `after T<n>`. Execution pauses after that task's internal reviewer approves, before commit.

At a prototype or review barrier the orchestrator sets the item to `USER_REVIEW`, leaves the change **uncommitted**, appends a review packet (change, exact run command, expected observable, provisional tasks) to `## User review log (implementation)`, and stops. The user then tests and gives a verdict:

- **approved** -> commit (item changes, any prototype doc, and plan dir), mark DONE, continue;
- **changes** -> developer follow-up with the user's feedback verbatim, then reviewer, back to `USER_REVIEW` (counts toward the max 5 cycles);
- **rejected** -> the user decides discard/keep/re-plan; the orchestrator never reverts on its own;
- **re-plan** -> stop and re-enter `/plan` on the same directory for a material change.

After user feedback the orchestrator may re-cut later provisional tasks vertically through the logged amendment path. Plans without `## Checkpoints` behave exactly as before.

## Plan amendments

Plans are not immutable: the orchestrator MAY amend `02_plan.md` / `02_T<n>_<slug>.md` / `02_proto_<slug>.md` when review, a checkpoint, or the code reveals a fact that is missing or contradicts the plan. Every amendment appends a **`## Plan amendments`** block to `03_impl.md` (`### C<n> - T<k>|<P<k>>: what changed, why, source, decider`), the affected task/prototype file keeps being the single source for its brief, and follow-up tasks are added as new `02_T<k>_<slug>.md` files + index rows + item-state rows. After a checkpoint, user feedback may trigger a vertical re-cut of later provisional tasks through the same path. `00_task.md` and `01_research.md` are never edited. A materially different goal is a full re-plan: re-enter `/plan` (or `/research` if the task itself changed) - no new directory is created just to revise.

## Durable-subagents (optional, Pi)

When `pi-durable-subagents` is installed, the skills prefer durable dispatch/resume:
- **Research/Plan**: `workflows/plan-scouts.js` can run scouts via durable `runs.run`; use it for both research and gap-filling plan scouts.
- **Implement**: orchestrator dispatches developer and reviewer as separate durable runs, keeps reviewer fresh-context, and on REQUEST_CHANGES sends `kind:"follow-up"` to the same developer run/session. The `dsa` column in `03_impl.md` tracks latest run refs for reconciliation.
- **Concurrency (DSA v1.8.0+)**: set `maxRunning` (host-wide concurrent agent calls; command calls excluded) and/or `maxWipPerOrigin` in durable-subagents `config.json` (e.g. `~/.pi/durable-subagents/config.json`) to limit parallelism. Set `maxRunning: 1` to run agent subagents one at a time on that machine. Let dsa schedule/queue; avoid skill-level env workarounds like `PI_MAX_PARALLEL_SUBAGENTS`.
- **Pause/resume**: use `drain`/`stop-all` to pause, then `pi-durable-subagents resume [wid]` (or `/subagents` resume) to continue. Do **not** use final `stop` for a resumable pause. `pi --continue` restores the Pi conversation but does not resume durable runs by itself.
- **Fallback**: if durable-subagents is not installed, or on OpenCode, workflows/skills use normal subagent dispatch behavior.

Phases stay decoupled: research produces only the facts, planning only the plan, implementation only the state; the plan directory is the hand-over.

## Task sizing

No fixed task count: the right number is whatever makes each task implementable from its brief alone. One deliverable, one success-check gate (one test cycle), and one fresh-reviewer gate per task. Budget: target 10-20% of a fresh context window (30% cap), usually 1-5 files, a 600-1,200-token brief (1,600 cap), and ~150 changed production LOC as a warning signal rather than a hard rule. Combine tasks that are too small to stand alone or share one test/reviewer verdict; split tasks with independent success checks, more than 5 files, two independently reviewable concerns, or a brief over the cap. A medium-sized model must be able to implement each task from its brief without a clarifying question. Prototype briefs use the same budget; their deliverable is a testable vertical slice, not production hardening. See the plan skill for the full right-sizing protocol. Only `detailed-v2` plans are supported; legacy/table-only plans must be re-planned.

## Wiring (done automatically by ./install.sh)

- Pi: `~/.pi/agent/agents/` = real dir with symlinked subagent files (`scout.md`, `developer.md`, `reviewer.md` only; `researcher.md`/`planner.md`/`orchestrator.md` are OpenCode primaries and are not exposed to Pi); **stock** subagent extension symlinked from pi's installed examples (`$(npm root)/pi/packages/coding-agent/examples/extensions/subagent/`); prompt templates from `<repo>/pi-prompts/`.
- OpenCode: `~/.config/opencode/agents/` = real dir with symlinked agent files (including the `researcher`, `planner` and `orchestrator` primaries); commands symlinked from `<repo>/opencode-commands/`; skills read natively from `~/.agents/skills`.
- Skills: each `<repo>/skills/<name>/` is symlinked into `~/.agents/skills/<name>` (per-directory links, so an existing `~/.agents` holding other skills is fine). Both harnesses follow symlinked skill directories.
- Workflows: optional durable-subagents workflow scripts live in `<repo>/workflows/`. `workflows/plan-scouts.js` runs research/plan scouts via `runs.run`; it can optionally accept `args.maxParallel`, but prefer durable-subagents config (`maxRunning` / `maxWipPerOrigin`) for host-wide concurrency control. This is a durable-subagents-only optimization; Pi without durable-subagents and OpenCode use their normal dispatch.
- All three skills set `disable-model-invocation: true`, so they are NOT advertised in the system prompt and the model will never auto-load them: the entry points are the `/research`, `/plan` and `/implement` prompt templates (Pi) / commands (OpenCode); `/skill:research <task>`, `/skill:plan <dir>` and `/skill:implement <dir>` also work directly in Pi.

## Frontmatter compatibility

Superset format: Pi reads `name`, `description`, `model` and ignores the rest; OpenCode reads `description`, `mode`, `model`, `permissions` and ignores unknown keys (`name`, `skills`). Do NOT add a `tools:` key — OpenCode V2 treats it as a deprecated V1 map and silently skips the agent when it's a string. Pi ignores `permissions:` (stock extension) — Pi enforcement is prompt-level only; OpenCode enforces natively. `model:` omitted -> inherit session model; provider names differ between harnesses, so pin models only in per-harness copies.

Role enforcement (single source of truth = `permissions:` frontmatter, enforced by OpenCode; Pi = prompt-level via skills):
- **researcher** (OpenCode primary only): source read/glob/grep/web/shell denied; read/glob allowed only under `.agents/plans/` (resume its own handover docs); edit only under `.agents/plans/` (`00_task.md`, `01_research.md`); only `scout` subagent + `research` skill allowed.
- **planner** (OpenCode primary only): source read/glob/grep/web/shell denied; read/glob allowed only under `.agents/plans/` (consume the handover); edit only under `.agents/plans/` (`02_plan.md` + `02_T<n>_<slug>.md` + optional `02_proto_<slug>.md`); only `scout` subagent + `plan` skill allowed.
- **orchestrator** (OpenCode primary only): edit denied except `.agents/plans/**` (creates/updates `03_impl.md`; may amend `02_plan.md`/`02_T<n>_<slug>.md`/`02_proto_<slug>.md` with logged evidence; pauses in `USER_REVIEW`; never edits `00_task.md`/`01_research.md`); shell explicitly ALLOWED (it owns the git commit boundary — committing is not an edit, so the edit rule keeps it out of source files); only developer/reviewer/scout subagents.
- **scout**: edit denied (the gatherer: files, git, web).
- **reviewer**: edit denied (runs checks, never fixes).
- **developer**: unrestricted (the single writer).

Note: `~/.config/opencode/agents` must be a real directory containing symlinked `.md` files — OpenCode does not follow a symlinked directory. `~/.pi/agent/agents` is also a real directory containing only Pi subagent symlinks (`scout`, `developer`, `reviewer`). `researcher.md`/`planner.md`/`orchestrator.md` are OpenCode primaries and are intentionally not installed into Pi's agent dir.
