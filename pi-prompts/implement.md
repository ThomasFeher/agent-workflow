---
description: "Phase 2 - execute a detailed-v4 plan directory (or its 03_plan.md; empty = latest/only planned dir; creates 04_impl.md) with optional prototype checkpoints and developer/reviewer cycles (max 5 per item), pauses in USER_REVIEW before commit at checkpoints, one commit per DONE task or approved prototype, plus fixup commits for amendments of already-committed items, autosquashed at all-DONE before the final report, at every all-DONE final report an opt-in offer to reflect on persistence candidates (a brief acknowledgement instead just after a reflection with nothing new since); a trivial single-edit request with no plan file (free-text argument) is done directly by the main session per the skill's Step 0 (no subagents, self-verified, committed)"
---
Load the `implement` skill and follow it exactly (the implement skill protocol).
If its instructions are not already in this message,
list the skill roots (~/.agents/skills/, ~/.pi/agent/skills/,
.agents/skills/) and read <root>/implement/SKILL.md from the first one that has
it.
When durable-subagents is available, prefer durable dispatch/resume;
use dsa config (`maxRunning` / `maxWipPerOrigin`) for host-wide concurrency
limits.
Argument (plan directory, its 03_plan.md, or a request —
a trivial single-edit request with no plan file takes the skill's Step 0 direct
path): $@
