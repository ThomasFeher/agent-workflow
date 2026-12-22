---
description: "Phase 0 - spec: bounded initial scan via scout subagents, then one batched user interview, writes .agents/plans/<YYYY-MM-DD>_<short-slug>/00_spec.md (provisional v0)"
---
Load the `spec` skill and follow it exactly (the spec skill protocol). If its instructions are not already in this message, list the skill roots (~/.agents/skills/, ~/.pi/agent/skills/, .agents/skills/) and read <root>/spec/SKILL.md from the first one that has it. When durable-subagents is available, prefer the plan-scouts workflow for scan scouting; use dsa config (`maxRunning` / `maxWipPerOrigin`) for host-wide concurrency limits. Task: $@
