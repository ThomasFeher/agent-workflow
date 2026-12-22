#!/bin/sh
# Install the shared agent-team tree into Pi and OpenCode.
# Run from the repo root (the dir containing agents/, skills/, pi-prompts/, opencode-commands/):
#   ./install.sh
# Everything is plain text + symlinks. Idempotent.
ROOT=$(cd "$(dirname "$0")" && pwd)

# --- agents ---
# OpenCode: real directory with symlinked files (it does not follow symlinked directories)
mkdir -p ~/.config/opencode/agents
for f in "$ROOT/agents"/*.md; do ln -sf "$f" ~/.config/opencode/agents/; done
# Pi: real directory with selected subagent symlinks (do not expose OpenCode primaries).
# specifier.md/planner.md/orchestrator.md are OpenCode primary agents; Pi uses
# prompts+skills and only needs scout/developer/reviewer as subagents.
PI_AGENTS_DIR=~/.pi/agent/agents
if [ -L "$PI_AGENTS_DIR" ]; then
  rm -f "$PI_AGENTS_DIR"
fi
mkdir -p "$PI_AGENTS_DIR"
for name in scout developer reviewer; do
  ln -sf "$ROOT/agents/$name.md" "$PI_AGENTS_DIR/$name.md"
done
rm -f "$PI_AGENTS_DIR/specifier.md" "$PI_AGENTS_DIR/researcher.md" "$PI_AGENTS_DIR/planner.md" "$PI_AGENTS_DIR/orchestrator.md"
# Stale symlinks from the pre-spec workflow (renamed files are not cleaned by the glob loops below).
rm -f ~/.config/opencode/agents/researcher.md ~/.config/opencode/commands/research.md ~/.pi/agent/prompts/research.md ~/.agents/skills/research

# --- skills ---
# Both Pi and OpenCode scan ~/.agents/skills natively (they follow symlinked
# directories), so link each skill directory individually. This works whether or
# not ~/.agents already exists as a real directory (e.g. holding other skills).
if [ "$ROOT" != "$HOME/.agents" ]; then
  mkdir -p ~/.agents/skills
  for d in "$ROOT"/skills/*/; do
    [ -f "$d/SKILL.md" ] || continue
    ln -sfn "${d%/}" ~/.agents/skills/
  done
fi

# --- Pi: stock subagent extension (from pi's installed examples) ---
PIEX="$(npm root 2>/dev/null)/pi/packages/coding-agent/examples/extensions/subagent"
if [ -f "$PIEX/index.ts" ]; then
  mkdir -p ~/.pi/agent/extensions/subagent
  ln -sf "$PIEX/index.ts" ~/.pi/agent/extensions/subagent/index.ts
  ln -sf "$PIEX/agents.ts" ~/.pi/agent/extensions/subagent/agents.ts
fi

# --- Pi prompt templates ---
mkdir -p ~/.pi/agent/prompts
for f in "$ROOT/pi-prompts"/*.md; do ln -sf "$f" ~/.pi/agent/prompts/; done

# --- OpenCode commands ---
mkdir -p ~/.config/opencode/commands
for f in "$ROOT/opencode-commands"/*.md; do ln -sf "$f" ~/.config/opencode/commands/; done

echo "Installed. Pi: run /spec, /plan then /implement (prompt templates). OpenCode: /spec, /plan then /implement (commands)."
