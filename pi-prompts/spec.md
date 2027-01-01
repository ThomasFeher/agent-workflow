---
description: "Phase 0 - spec: bounded initial scan via scout subagents, then targeted research (owns 01_research.md) interleaved with frontier-round grill interviews (glossary terms sharpened and written inline), writes .agents/plans/<YYYY-MM-DD>_<short-slug>/00_spec.md (provisional v0) + 01_research.md (ready)"
---
Load the `spec` skill and follow it exactly (the spec skill protocol).
If its instructions are not already in this message,
list the skill roots (~/.agents/skills/, ~/.pi/agent/skills/,
.agents/skills/) and read <root>/spec/SKILL.md from the first one that has it.
When durable-subagents is available,
prefer the plan-scouts workflow
at `$HOME/.agents/workflows/plan-scouts.js` (absolute path, `$HOME` expanded)
for scan scouting;
if that file is missing or fails to load, fall back once to normal
durable-subagents scout dispatch for the rest of the run —
never search for it, guess other paths, or retry it;
use dsa config (`maxRunning` / `maxWipPerOrigin`) for host-wide concurrency
limits.
Task: $@
