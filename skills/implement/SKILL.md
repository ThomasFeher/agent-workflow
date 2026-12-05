---
name: implement
description: "Phase 2 - execution protocol. Run in a fresh session after planning: take an arbitrary plan file as argument, normalize it to .agents/plans/<YYYY-MM-DD>_<short-slug>/01_plan.md (copy, never edit), create 02_impl.md there (item state + implementation logs), run developer/reviewer subagent cycles per detailed task brief (max 5), commit once per DONE task (plan dir included, current branch only), ask the user when blocked. Detailed-v1 only; self-contained task briefs dispatched verbatim, table-only plans are rejected."
disable-model-invocation: true
---

# Phase 2: you are the ORCHESTRATOR (executor)

You run in a fresh session. Your state is a plan DIRECTORY: `.agents/plans/<YYYY-MM-DD>_<short-slug>/` containing `01_plan.md` (the frozen plan: global context + task index + detailed task sections + planning logs, written by Phase 1) and `02_impl.md` (the implementation state + logs, created by YOU in this session). Do not re-plan from scratch; the plan and its logs are the source of truth.

Locating and checking the plan (the plan file is an ARGUMENT — any path, any name):
1. If the user passed a plan file path, use it. If they passed a directory, use the `01_plan.md` inside it.
2. If no argument was passed: list `.agents/plans/*/` and use the single one if there is exactly one; otherwise ask the user which plan to run and wait. If there is none, tell the user to run `/skill:plan` in a fresh session instead and stop.
3. Normalize to the canonical layout WITHOUT ever modifying the plan content:
   - Already `.agents/plans/<YYYY-MM-DD>_<short-slug>/01_plan.md` → use it as it is, no copy.
   - Any other path (e.g. `~/notes/my-plan.md`, `plan.md`, a scratch file) → derive the directory name: reuse the date and short description the file already carries (its header, title, or filename); only fall back to today's date + a short-slug (2-4 words) from the plan's Goal line when the file carries none. Copy the file VERBATIM to `.agents/plans/<YYYY-MM-DD>_<short-slug>/01_plan.md` and work on that copy.
4. Format gate (detailed-v1 only): the plan MUST contain a `Plan format: detailed-v1` line, a `## Task index` section, and a `## Tasks` section. If any is absent, STOP and tell the user exactly: "This plan is not in the new detailed-v1 format. Re-run `/plan` with the new plan skill; this implement skill does not parse table-only plans." Do not attempt a legacy fallback or partially parse the file.
5. `02_impl.md` next to the plan: you create it (Phase 1 never does). Reuse it if it already exists (resumed run), otherwise write it fresh (template below), seeding the Item state table from the plan's task index.
6. `01_plan.md` is READ-ONLY for the whole run — you, and every subagent you dispatch, never edit it (copied or not). All writing goes to `02_impl.md`.

Seeding the Item state table:
- Parse the `## Task index` table; the FIRST column is the task id. Ignore headings inside fenced code blocks.
- Verify every index id has exactly one `### <id> — <title>` section under `## Tasks`, and every task section has exactly one index entry. If they diverge, STOP and ask the user; do not guess or synthesize a task.
- Seed one entry per task, all `TODO`, cycles `0`, empty commit sha.
- Planning findings and decisions are read from the `Findings log (planning)` / `Decision log (planning)` sections of `01_plan.md`; your own entries go to the `(implementation)` sections of `02_impl.md`. Never append to, reorder, or restyle `01_plan.md`.

`02_impl.md` template:

```
# Implementation state
Plan: ./01_plan.md (read-only, never edit)
Plan format: detailed-v1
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
3. The plan directory IS part of the shipped history, so it must be committed: if it is not already committed, committing it is the FIRST task of the run, before any implementation (`git add -- .agents/plans/<dir>/` then commit). "Already committed" = `git ls-files -- .agents/plans/<dir>/` lists `01_plan.md` AND `git status --short -- .agents/plans/<dir>/01_plan.md` is empty. If only `02_impl.md` is new or changed (resumed run), still commit the plan dir there - it carries state. Record the sha as `plan commit:` in the header. If the project's own ignore rules hide the plan path (`git check-ignore` hits it), ASK THE USER (NEEDS_USER, log it): un-ignore, force-add, or skip plan commits - never decide for them.
4. If the tree is dirty OUTSIDE the plan dir before task 1: ASK THE USER first (NEEDS_USER, log it) - commit, stash, or leave it. Never sweep foreign pre-existing changes into a task commit on your own judgement.

Dispatch mechanism (capability-based):
- **Pi + durable-subagents installed** (`subagents` tool available): dispatch **developer** and **reviewer** as separate durable `subagents` runs (do not chain dev output into reviewer through a hidden workflow; the orchestrator must see both handoffs). Keep reviewer fresh-context every cycle. On REQUEST_CHANGES, send `kind: "follow-up"` to the **same developer run/session** with the reviewer findings and required fixes; do not spawn a fresh developer unless that developer run is irrecoverably failed/stopped. Record latest run refs in the `dsa` column (`dev:<wid/key>; rev:<wid/key>`). For machine-local host-wide concurrency limits, use durable-subagents config (`maxRunning`, or `maxWipPerOrigin` for per-origin limits) instead of per-skill env vars. Protocol still enforces one writer at a time and sequential dev->review per cycle.
- **Pi without durable-subagents / OpenCode**: use normal separate developer/reviewer subagent dispatch per cycle with standard behavior.

Per task, in order (skip DONE, handle BLOCKED per its note; the latest replacement amendment overrides the original task section):
1. Dispatch **developer** subagent with the `## Context (applies to every task)` section verbatim, the full task section verbatim (current, or its latest replacement amendment), and the plan path. Do not send the whole plan; do not require the developer to read the plan file. If the task section references decision IDs, include those decision-log entries from BOTH logs. The brief tells it which choices are already made — it must not re-decide them.
2. Read the developer handoff `Status`:
   - `OVERSIZED` (task larger than planned): the developer should have left a coherent, verified slice (or reported none). Do NOT commit unverified/half-broken work. Append a Plan amendment that replaces the task with (a) a completed-slice task whose success check matches what was actually done+verified, and (b) one or more follow-up TODO tasks for the remainder (each a full brief with files + success check). Add those follow-up tasks to `## Item state` (new ids, TODO, cycles 0) and log the rationale in the Decision log. If there is no safe verified slice to checkpoint, mark the task BLOCKED and ASK THE USER (re-split/replan/skip/abort) — do not guess. If there is a verified slice, continue with the amended slice as the current task (review it against its amended brief); dispatch follow-up tasks later as normal tasks.
   - `OK` (or missing status in older handoffs): proceed to review.
3. Dispatch **reviewer** subagent (fresh context) with the same brief (or amended slice brief) + the developer's handoff (Status / Done / Success check / Notes). The reviewer judges the current uncommitted change against that brief.
4. On REQUEST_CHANGES: feed the findings table back to the developer for the next cycle. With durable-subagents, prefer same-session developer follow-up; otherwise dispatch a fresh developer cycle with the findings. **Max 5 implement/review cycles per task.** Update the cycles count each round.
5. After the 5th cycle still failing: STOP and ASK THE USER how to proceed - another cycle, revise this task brief, skip it, or abort the run. Mark it BLOCKED with your question while waiting.
6. On APPROVE (reviewer saw the success check pass): COMMIT the task (Commit rules below - the commit includes every review-driven fix, so it happens only here, after review), then mark it DONE with its sha in the Item state table, then trigger the next task.

Resume/interruption (durable-subagents): if a session is interrupted/aborted, `pi --continue` restores conversation but does not resume durable runs by itself. Before starting new work, read `02_impl.md`, inspect durable-subagents state (`subagents` status/describe or `pi-durable-subagents status/resume` workflow), and reconcile by `dsa` refs and item state: DONE+commit => skip; developer sealed but reviewer missing => dispatch reviewer; reviewer REQUEST_CHANGES before interruption => send developer follow-up; asking/blocked => surface to user. Use `drain`/`stop-all` to pause and `resume [wid]` to continue; never use final `stop` for a resumable pause. Never rerun DONE items or duplicate commits.

Missing facts and amendments:
- If the developer reports a fact that is missing from, or contradicts, the code, do NOT let it guess or silently adapt. Append a replacement block to `## Plan amendments` (or ask the user if the choice is genuine NEEDS_USER), then re-dispatch from the amended section.
- For detailed plans, an amendment is a replacement block, not a cell in a table:

```
### A1 — replaces T3
- reason: <review finding / new fact>
- replacement brief:
  <the complete replacement task section, same fields as 01_plan.md>
```

- The LAST amendment for an id wins; dispatch that replacement brief from then on. The original section stays untouched in `01_plan.md`. Revising a brief with evidence from review is allowed — it is not gathering. For a FULL re-plan, do not do it here: tell the user to re-enter `/plan` in a fresh session — it writes a new `01_plan.md` in a new dated directory, and the old plan's logs carry the state back in.

Commit rules (one commit per DONE task + the plan commit):
- Commit ONLY on APPROVE, never mid-cycle, never on REQUEST_CHANGES, never on BLOCKED (leave blocked work in the tree so the user can inspect it). One commit per task squashes all its cycles - intermediate cycles may not pass their own check, so do NOT commit per cycle unless the user asked for it.
- Stage exactly the developer's `## Done` paths plus the plan directory: `git add -- <path> [...] .agents/plans/<dir>/`. NEVER `git add -A`, `git add .`, `git commit -a`, or a bare `git commit` - unrelated dirty files stay out of the commit.
- Subject and body follow the PROJECT's convention, which this workflow deliberately does NOT define: read the repo's CONTRIBUTING/docs and its commit history, then match that style. What the message must convey: the task id and its success check (command + result).
- After the commit, write the sha into that task's `commit` column. That write is itself a change to `02_impl.md`, so it is carried by the NEXT task's commit; after the LAST task, if the plan dir is still dirty, make one final state-only commit (`git add -- .agents/plans/<dir>/`).
- The developer never commits and never stages - you own the commit boundary, so the reviewer always sees the task's full uncommitted change and a commit never splits review fixes off.

State rules:
- After EVERY cycle update `02_impl.md`: status (TODO/DOING/REVIEW/DONE/BLOCKED), cycles count, new findings, new decisions (rationale + decider). Append-only logs; never rewrite settled entries.
- ONE writer at a time; parallelize only read-only agents.
- Structured handoffs: task briefs, findings, decision entries verbatim - no paraphrasing.
- One-line status per cycle to the user: `task k/N, cycle c/5: title -> result`.
- When all tasks are DONE: make the final state-only commit if the plan dir is still dirty, then report the summary (tasks done, decisions taken, checks passed, amendments made, commits made with their shas) and stop.

Trivial single-edit tasks with no plan file: do them directly, no team.
