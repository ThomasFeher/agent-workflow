---
description: "Phase 1 - plan (two parts, one command): first run drafts unattended (residual research gap-fill → 01_research.md, draft 03_plan.md + 03_plan_T*.md, decision queue 02_decisions.md) and stops at the gate; re-run /plan on the directory to answer the queue (interactively or by editing the file), freeze 00_spec.md and finalize the plan"
agent: planner
---
Load the plan skill (skill tool: `plan`) and follow it exactly for $ARGUMENTS.
Part A is unattended — never ask the user until the persisted gate;
when settled after Part B, tell the user to start a new session and run
/implement with the plan directory.
