---
name: implement
description: "Phase 2 - execution protocol. Run in a fresh session after planning: take the plan directory (or its 02_plan.md) as argument, gate it as detailed-v2, create 03_impl.md there, run developer/reviewer subagent cycles per self-contained task brief (max 5), commit once per DONE task (plan dir included, current branch only), ask the user when blocked. Plan docs may be amended with evidence and every amendment is logged in 03_impl.md. Legacy/table-only plans are rejected."
disable-model-invocation: true
---

# Phase 2: you are the ORCHESTRATOR (executor)

You run in a fresh session. Your state is a plan DIRECTORY: `.agents/plans/<YYYY-MM-DD>_<short-slug>/` created by the research phase, containing:
- `00_task.md` - the user's request verbatim (never edited).
- `01_research.md` - the Phase-0 facts and gaps (planning input, never rewritten).
- `02_plan.md` - the plan overview: pointers, global context, task index, planning logs, coverage check, handoff.
- `02_<id>_<slug>.md` - one self-contained task brief per task.
- `03_impl.md` - the implementation state + logs, created by YOU in this session.

Do not re-plan from scratch; the plan docs are the source of truth. You never edit `00_task.md` or `01_research.md`. You MAY amend `02_plan.md` / `02_<id>_<slug>.md` with evidence (a fact that is missing from, or contradicts, the code), and every amendment is logged in `03_impl.md` `## Plan amendments`.

Locating and checking the plan (the argument is a plan directory or a document inside it):
1. If the user passed a plan directory, use it. If they passed `02_plan.md` (or another document inside a plan directory), resolve to that directory.
2. If no argument was passed: list `.agents/plans/*/` and use the single directory that has `02_plan.md`; if several, ask the user which plan to run and wait. If there is none but a research directory exists (`00_task.md` + `01_research.md` only), tell the user to run `/plan` first; if there is none at all, tell them to run `/research` first. Stop.
3. A directory without `02_plan.md` is not implementable: STOP and tell the user to run `/plan` first. Plans live only under `.agents/plans/`; do not accept or normalize plan files from arbitrary paths.
4. Format gate (detailed-v2 only): `00_task.md` and `01_research.md` must exist; `02_plan.md` MUST contain a `Plan format: detailed-v2` line and a `## Task index` section; every index row's task link MUST resolve to an existing `02_<id>_<slug>.md`; every task file MUST contain a `Plan:` pointer to `02_plan.md`; the index and the task files MUST be 1:1. If anything is absent or diverges, STOP and tell the user exactly: "This plan is not a complete detailed-v2 plan (00_task.md + 01_research.md + 02_plan.md + 02_<id>_<slug>.md). Re-run `/plan` with the new plan skill; this implement skill does not parse legacy or table-only plans." Do not attempt a legacy fallback, do not partially parse the file, and do not synthesize a task.
5. `03_impl.md` next to the plan docs: you create it (no earlier phase does). Reuse it if it already exists (resumed run), otherwise write it fresh (template below), seeding the Item state table from `02_plan.md`'s task index.
6. All writing goes to `03_impl.md` and, for logged amendments, to the `02_*.md` plan docs. `00_task.md` and `01_research.md` are never edited.

Seeding the Item state table:
- Parse the `## Task index` table in `02_plan.md`; the FIRST column is the task id and the title cell links the task file. Ignore headings inside fenced code blocks.
- Verify every index id has exactly one task file (matching `id:` frontmatter / `# <id>` heading), and every `02_<id>_<slug>.md` has exactly one index entry. If they diverge, STOP and ask the user; do not guess or synthesize a task.
- Seed one entry per task, all `TODO`, cycles `0`, empty commit sha.
- Planning findings and decisions are read from `02_plan.md`; your own entries go to the `(implementation)` sections of `03_impl.md`. Never rewrite the planning logs.

`03_impl.md` template:

```
---
type: plan-implementation-state
title: <goal> — implementation state
---
# Implementation state
Plan: ./02_plan.md (overview; task briefs are 02_<id>_<slug>.md)
Plan format: detailed-v2
VCS: git | branch: <current branch, never changed by you> | base: <HEAD sha at run start> | plan commit: <sha>

## Item state
| id | status (TODO | DOING | REVIEW | DONE | BLOCKED(user-decision)) | cycles | commit (sha) | dsa (optional) |
|----|-------------------------------|--------|--------------|----------------|
| T1 | TODO                          | 0      |              |                |

## Findings log (implementation)
- [developer|reviewer|scout] fact — source (file:line / command output)

## Decision log (implementation)
| # | decision | rationale | decider (agent|user) | status (JUSTIFIED | NEEDS_USER resolved) |

## Plan amendments
```

The `dsa` column is optional/backward-compatible: leave it empty on Pi without durable-subagents, on OpenCode, or in old plans that omit it. When using durable-subagents, record latest run refs such as `dev:<wid/key>; rev:<wid/key>` so interrupted runs can be reconciled.

BEFORE the first task — VCS pre-flight, once, in this order:
1. Not a git repo (`git rev-parse` fails): write `VCS: none` in the header, tell the user, skip EVERY commit rule below, and run the tasks uncommitted.
2. Current branch only: never create/switch/delete a branch, never `git worktree`, `git stash`, `git revert`, `git checkout`, never `--amend`, never force-push - on your own initiative. Record `branch:` and `base:` (HEAD sha) in the header.
3. The plan directory IS part of the shipped history, so it must be committed: if the planning docs are not already committed, committing them is the FIRST task of the run, before any implementation (`git add -- .agents/plans/<dir>/` then commit). "Already committed" = `git ls-files -- .agents/plans/<dir>/` lists `00_task.md`, `01_research.md`, `02_plan.md`, and every `02_<id>_<slug>.md`, AND `git status --short` is empty for those paths. `03_impl.md` is mutable state and does not affect this check; if only it is new or changed (resumed run), still commit the plan dir there - it carries state. Record the sha as `plan commit:` in the header. If the project's own ignore rules hide the plan path (`git check-ignore` hits it), ASK THE USER (NEEDS_USER, log it): un-ignore, force-add, or skip plan commits - never decide for them.
4. If the tree is dirty OUTSIDE the plan dir before task 1: ASK THE USER first (NEEDS_USER, log it) - commit, stash, or leave it. Never sweep foreign pre-existing changes into a task commit on your own judgement.

Dispatch mechanism (capability-based):
- **Pi + durable-subagents installed** (`subagents` tool available): dispatch **developer** and **reviewer** as separate durable `subagents` runs (do not chain dev output into reviewer through a hidden workflow; the orchestrator must see both handoffs). Keep reviewer fresh-context every cycle. On REQUEST_CHANGES, send `kind: "follow-up"` to the **same developer run/session** with the reviewer findings and required fixes; do not spawn a fresh developer unless that developer run is irrecoverably failed/stopped. Record latest run refs in the `dsa` column (`dev:<wid/key>; rev:<wid/key>`). For machine-local host-wide concurrency limits, use durable-subagents config (`maxRunning`, or `maxWipPerOrigin` for per-origin limits) instead of per-skill env vars. Protocol still enforces one writer at a time and sequential dev->review per cycle.
- **Pi without durable-subagents / OpenCode**: use normal separate developer/reviewer subagent dispatch per cycle with standard behavior.

Per task, in order (skip DONE, handle BLOCKED per its note; always dispatch the CURRENT task file content):
1. Dispatch **developer** subagent with the `## Context (applies to every task)` section from `02_plan.md` verbatim, the full current task file content verbatim, and the plan dir + task file paths. Do not send the whole plan; do not require the developer to read other docs. If the task references decision IDs, include those decision-log entries from `02_plan.md`. The brief tells it which choices are already made - it must not re-decide them.
2. Read the developer handoff `Status`:
   - `OVERSIZED` (task larger than planned): the developer should have left a coherent, verified slice (or reported none). Do NOT commit unverified/half-broken work. Amend the plan: append a `## Plan amendments` block to `03_impl.md` (`### C<n> - T<k> (split)` with the reason, decider, and what was verified); rewrite the current task file's scope + success check to match the verified slice; create one or more follow-up `02_T<k>_<slug>.md` files for the remainder (each a full brief with files + success check); add the follow-ups to the `02_plan.md` Task index and to the `## Item state` table (new ids, TODO, cycles 0). If there is no safe verified slice to checkpoint, mark the task BLOCKED and ASK THE USER (re-split/replan/skip/abort) - do not guess. If there is a verified slice, review it against its amended brief, commit it, then continue with the follow-ups as normal tasks.
   - `OK` (or missing status in older handoffs): proceed to review.
3. Dispatch **reviewer** subagent (fresh context) with the same global context + current task file + the developer's handoff (Status / Done / Success check / Notes). The reviewer judges the current uncommitted change against that brief.
4. On REQUEST_CHANGES: feed the findings table back to the developer for the next cycle. With durable-subagents, prefer same-session developer follow-up; otherwise dispatch a fresh developer cycle with the findings. **Max 5 implement/review cycles per task.** Update the cycles count each round.
5. After the 5th cycle still failing: STOP and ASK THE USER how to proceed - another cycle, revise this task brief, skip it, or abort the run. Mark it BLOCKED with your question while waiting.
6. On APPROVE (reviewer saw the success check pass): COMMIT the task (Commit rules below - the commit includes every review-driven fix, so it happens only here, after review), then mark it DONE with its sha in the Item state table, then trigger the next task.

Missing facts and amendments (plans may change):
- If the developer reports a fact that is missing from, or contradicts, the code, do NOT let it guess or silently adapt. If the fact needs gathering, dispatch a **scout** subagent (read-only) for it, then amend the affected `02_<id>_<slug>.md` (and the `02_plan.md` index/context if scope changed) with the evidence, and append a `## Plan amendments` block to `03_impl.md`: what changed, reason, source, decider. Re-dispatch from the amended task file.
- The current task file is always the single source for the brief. Do not keep an alternative copy elsewhere.
- A FULL re-plan (the goal changed materially) is not done here: tell the user to re-enter `/plan` (or `/research` if the task itself changed). Plans may be revised in place; do not create a new directory just to revise.

Resume/interruption (durable-subagents): if a session is interrupted/aborted, `pi --continue` restores conversation but does not resume durable runs by itself. Before starting new work, read `03_impl.md`, inspect durable-subagents state (`subagents` status/describe or `pi-durable-subagents status/resume` workflow), and reconcile by `dsa` refs and item state: DONE+commit => skip; developer sealed but reviewer missing => dispatch reviewer; reviewer REQUEST_CHANGES before interruption => send developer follow-up; asking/blocked => surface to user. Use `drain`/`stop-all` to pause and `resume [wid]` to continue; never use final `stop` for a resumable pause. Never rerun DONE items or duplicate commits.

Commit rules (one commit per DONE task + the plan commit):
- Commit ONLY on APPROVE, never mid-cycle, never on REQUEST_CHANGES, never on BLOCKED (leave blocked work in the tree so the user can inspect it). One commit per task squashes all its cycles - intermediate cycles may not pass their own check, so do NOT commit per cycle unless the user asked for it.
- Stage exactly the developer's `## Done` paths plus the plan directory: `git add -- <path> [...] .agents/plans/<dir>/`. NEVER `git add -A`, `git add .`, `git commit -a`, or a bare `git commit` - unrelated dirty files stay out of the commit.
- Subject and body follow the PROJECT's convention, which this workflow deliberately does NOT define: read the repo's CONTRIBUTING/docs and its commit history, then match that style. What the message must convey: the task id and its success check (command + result).
- After the commit, write the sha into that task's `commit` column. That write is itself a change to `03_impl.md`, so it is carried by the NEXT task's commit; after the LAST task, if the plan dir is still dirty, make one final state-only commit (`git add -- .agents/plans/<dir>/`).
- The developer never commits and never stages - you own the commit boundary, so the reviewer always sees the task's full uncommitted change and a commit never splits review fixes off.

State rules:
- After EVERY cycle update `03_impl.md`: status (TODO/DOING/REVIEW/DONE/BLOCKED), cycles count, new findings, new decisions (rationale + decider), and `## Plan amendments` when the plan docs were amended. Append-only logs; never rewrite settled entries.
- ONE writer at a time; parallelize only read-only agents.
- Structured handoffs: task briefs, findings, decision entries verbatim - no paraphrasing.
- One-line status per cycle to the user: `task k/N, cycle c/5: title -> result`.
- When all tasks are DONE: make the final state-only commit if the plan dir is still dirty, then report the summary (tasks done, decisions taken, checks passed, plan amendments made, commits made with their shas) and stop.

Trivial single-edit tasks with no plan file: do them directly, no team.
