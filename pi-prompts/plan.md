---
description: "Phase 1 - plan (two parts, one command): first run drafts unattended (residual research gap-fill → 01_research.md, draft 03_plan.md + 03_plan_T*.md, decision queue 02_decisions.md) and stops at the gate; re-run /plan on the directory to answer the queue (interactively or by editing the file), freeze 00_spec.md and finalize the plan"
---
Load the `plan` skill and follow it exactly (the plan skill protocol).
If its instructions are not already in this message,
list the skill roots (~/.agents/skills/, ~/.pi/agent/skills/,
.agents/skills/) and read <root>/plan/SKILL.md from the first one that has it.
When durable-subagents is available,
prefer the plan-scouts workflow
at `$HOME/.agents/workflows/plan-scouts.js` (absolute path, `$HOME` expanded)
for targeted-research scouting;
if that file is missing or fails to load, fall back once to normal
durable-subagents scout dispatch for the rest of the run —
never search for it, guess other paths, or retry it;
use dsa config (`maxRunning` / `maxWipPerOrigin`) for host-wide concurrency
limits.
Part A is unattended — never ask the user until the persisted gate;
on a gate-pending directory this run is Part B
(validate/resolve/freeze/finalize).
Plan directory or spec handover: $@
