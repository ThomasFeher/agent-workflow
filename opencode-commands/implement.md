---
description: "Phase 2 - execute a detailed-v4 plan (argument: the plan directory or its 03_plan.md; empty = latest/only planned dir); creates 04_impl.md there, runs optional prototype checkpoints and developer/reviewer cycles (max 5 per item), pauses in USER_REVIEW before commit at checkpoints, one commit per DONE task or approved prototype, plus fixup commits for amendments of already-committed items, autosquashed at all-DONE before the final report, at every all-DONE final report an opt-in offer to reflect on persistence candidates (a brief acknowledgement instead just after a reflection with nothing new since); a trivial single-edit request with no plan file (free-text argument) is done directly by the orchestrator per the skill's Step 0 (no subagents, self-verified, committed)"
agent: orchestrator
---
Load the implement skill (skill tool: `implement`) and follow it exactly for $ARGUMENTS.
