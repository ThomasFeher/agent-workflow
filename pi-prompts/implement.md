---
description: "Phase 2 - execute a detailed-v2 plan directory (or its 02_plan.md; empty = latest/only planned dir; creates 03_impl.md) with developer/reviewer cycles (max 5 per task), one commit per DONE task"
---
Load the `implement` skill and follow it exactly (the implement skill protocol). If its instructions are not already in this message, list the skill roots (~/.agents/skills/, ~/.pi/agent/skills/, .agents/skills/) and read <root>/implement/SKILL.md from the first one that has it. When durable-subagents is available, prefer durable dispatch/resume; use dsa config (`maxRunning` / `maxWipPerOrigin`) for host-wide concurrency limits. Plan directory or 02_plan.md: $@
