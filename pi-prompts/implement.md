---
description: "Phase 2 - execute a plan file (argument: any path; normalized to .agents/plans/<YYYY-MM-DD>_<short-slug>/01_plan.md, never edited; creates 02_impl.md there) with developer/reviewer cycles (max 5 per item), one commit per DONE item"
---
Load the `implement` skill and follow it exactly (the implement skill protocol). If its instructions are not already in this message, list the skill roots (~/.agents/skills/, ~/.pi/agent/skills/, .agents/skills/) and read <root>/implement/SKILL.md from the first one that has it. When durable-subagents is available, prefer durable dispatch/resume; use dsa config (`maxRunning` / `maxWipPerOrigin`) for host-wide concurrency limits. Plan file/directory: $@
