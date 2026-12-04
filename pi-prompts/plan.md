---
description: "Phase 1 - plan only: gather via scout subagents, ask user about NEEDS_USER decisions, write .agents/plans/<YYYY-MM-DD>_<short-slug>/01_plan.md (frozen)"
---
Load the `plan` skill and follow it exactly (the plan skill protocol). If its instructions are not already in this message, list the skill roots (~/.agents/skills/, ~/.pi/agent/skills/, .agents/skills/) and read <root>/plan/SKILL.md from the first one that has it. When durable-subagents plan scouting is available, prefer the plan-scouts workflow; use dsa config (`maxRunning` / `maxWipPerOrigin`) for host-wide concurrency limits. Task: $@
