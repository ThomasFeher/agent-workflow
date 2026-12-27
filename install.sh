#!/bin/sh
# Install the shared agent-team tree into Pi and OpenCode.
# Run from the repo root (the dir containing agents/, skills/, pi-prompts/, opencode-commands/):
#   ./install.sh              global install (Pi model pins from ~/.agents/agent-models.json)
#   ./install.sh --project DIR  render Pi model shadows into DIR/.pi/agents/ from
#                               DIR/.pi/agent-models.json, then exit
# Everything is plain text + symlinks, except Pi agents pinned in a pin file,
# which are rendered copies with `model:` injected (see README "Per-agent
# models"). OpenCode pins need no rendering (native opencode.jsonc merge).
# Idempotent.
ROOT=$(cd "$(dirname "$0")" && pwd)

# --- per-agent model pins (Pi rendering) ---
# Canonical agents/*.md stay model-less (inherit). Only the `pi` key is read
# here; schema in agent-models.example.json: { "scout": { "pi": "provider/id" } }
PI_SUBAGENTS="scout developer reviewer"

pi_model() { # $1 = pin file, $2 = agent name -> pinned model or empty
  [ -f "$1" ] || return 0
  if command -v jq >/dev/null 2>&1; then
    jq -r --arg a "$2" '(.[$a].pi // empty) | if type == "string" then . else empty end' "$1" 2>/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    python3 -c 'import json,sys
try:
    v = (json.load(open(sys.argv[1])).get(sys.argv[2]) or {}).get("pi", "")
except Exception:
    v = ""
print(v if isinstance(v, str) else "")' "$1" "$2" 2>/dev/null
  fi
}

render_agent() { # $1 = canonical src, $2 = dest, $3 = model
  MODEL="$3" awk '
    BEGIN { m = ENVIRON["MODEL"] }
    NR == 1 { print; next }
    /^model:/ { next }
    !done && /^---$/ { print "model: " m; done = 1; print; next }
    { print }
  ' "$1" > "$2.tmp" && mv "$2.tmp" "$2"
}

warn_unparsed_pins() { # $1 = pin file
  if [ -f "$1" ] && ! command -v jq >/dev/null 2>&1 && ! command -v python3 >/dev/null 2>&1; then
    echo "warning: $1 exists but neither jq nor python3 is available; ignoring Pi model pins" >&2
  fi
}

case "${1:-}" in
  ""|--project) ;;
  *) echo "usage: $0 [--project <existing-dir>]" >&2; exit 2 ;;
esac

if [ "${1:-}" = "--project" ]; then
  [ -n "${2:-}" ] && [ -d "$2" ] || { echo "usage: $0 --project <existing-dir>" >&2; exit 2; }
  PDIR=$(cd "$2" && pwd)
  PINS="$PDIR/.pi/agent-models.json"
  if [ ! -f "$PINS" ]; then
    echo "No project pins at $PINS - nothing to do. Copy $ROOT/agent-models.example.json there, edit the pi models, re-run."
    exit 0
  fi
  warn_unparsed_pins "$PINS"
  mkdir -p "$PDIR/.pi/agents"
  for name in $PI_SUBAGENTS; do
    m=$(pi_model "$PINS" "$name")
    if [ -n "$m" ]; then
      render_agent "$ROOT/agents/$name.md" "$PDIR/.pi/agents/$name.md" "$m"
      echo "project pin: $name -> $m ($PDIR/.pi/agents/$name.md)"
    else
      rm -f "$PDIR/.pi/agents/$name.md"
    fi
  done
  exit 0
fi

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
# Pinned Pi agents are rendered real files (`model:` injected into a copy of
# the canonical file); unpinned agents stay symlinks. Re-run ./install.sh
# after editing pins. Installed copies are generated - do not hand-edit them.
PI_PINS="$HOME/.agents/agent-models.json"
warn_unparsed_pins "$PI_PINS"
for name in $PI_SUBAGENTS; do
  m=$(pi_model "$PI_PINS" "$name")
  if [ -n "$m" ]; then
    render_agent "$ROOT/agents/$name.md" "$PI_AGENTS_DIR/$name.md" "$m"
  else
    ln -sf "$ROOT/agents/$name.md" "$PI_AGENTS_DIR/$name.md"
  fi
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

echo "Installed. Pi: run /spec, /plan then /implement (prompt templates). OpenCode: /spec, /plan then /implement (commands). Pi model pins (if any) were rendered from $PI_PINS; edit it and re-run to change them."
