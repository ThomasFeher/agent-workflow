#!/bin/sh
# Install the shared agent-team tree into Pi and OpenCode.
# Run from the repo root (the dir containing agents/, skills/, pi-prompts/,
# opencode-commands/):
#   ./install.sh              global install (Pi model pins from ~/.agents/agent-models.json)
#   ./install.sh --project DIR  render Pi model shadows into DIR/.pi/agents/ from
#                               DIR/.pi/agent-models.json, then exit
#   ./install.sh --list-models [--project DIR] [search]
#                               list available models per harness, show effective
#                               pins, validate them; read-only, exits 1 on unknown pins.
#                               Optional [search] filters the model lists only
#                               (OpenCode: substring match; Pi: fuzzy search) -
#                               pins are always shown in full and validated
#                               against the unfiltered lists. Default project
#                               context for pins is the current directory.
# Everything is plain text + symlinks, except Pi agents pinned in a pin file,
# which are rendered copies with `model:` injected
# (see README "Per-agent models").
# OpenCode pins need no rendering (native opencode.jsonc merge).
# Idempotent.
ROOT=$(cd "$(dirname "$0")" && pwd)

# --- per-agent model pins (Pi rendering) ---
# Canonical agents/*.md stay model-less (inherit).
# Only the `pi` key is read here; schema in agent-models.example.json:
# { "scout": { "pi": "provider/id" } }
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

# --- --list-models: discovery + pin validation (read-only) ---
ALL_AGENTS="specifier planner orchestrator scout developer reviewer"

lm_strip_thinking() { # $1 = pi pin -> same without :thinking suffix
  case "$1" in
    *:off|*:minimal|*:low|*:medium|*:high|*:xhigh) printf '%s' "${1%:*}" ;;
    *) printf '%s' "$1" ;;
  esac
}

list_models() { # $1 = project dir, $2 = search filter (may be empty); returns 1 if any pin is unknown
  lm_proj=$1; lm_search=$2; lm_status=0
  lm_oc=$(mktemp); lm_ocagents=$(mktemp); lm_ocpins=$(mktemp)
  lm_piraw=$(mktemp); lm_piids=$(mktemp); lm_pidisp=$(mktemp)
  trap 'rm -f "$lm_oc" "$lm_ocagents" "$lm_ocpins" "$lm_piraw" "$lm_piids" "$lm_pidisp"' EXIT INT TERM

  if [ -n "$lm_search" ]; then
    echo "search filter: '$lm_search' (applies to the model lists only; pins below are shown in full and validated against the unfiltered lists)"
  fi
  echo "== OpenCode: available models (pin format: provider/model[#variant]) =="
  lm_have_oc=1
  if command -v opencode >/dev/null 2>&1; then
    if opencode models >"$lm_oc" 2>/dev/null; then
      if [ -n "$lm_search" ]; then
        grep -F -- "$lm_search" "$lm_oc" || echo "  (no models matching '$lm_search'; try: opencode models)"
      else
        cat "$lm_oc"
      fi
    else
      lm_have_oc=0; echo "  'opencode models' failed - run it directly to see why."
    fi
  else
    lm_have_oc=0; echo "  opencode not found - skipped."
  fi

  echo "== OpenCode: effective pins (project: $lm_proj; inherit = session model) =="
  if [ "$lm_have_oc" = 1 ]; then
    if (cd "$lm_proj" && opencode --standalone debug agents) >"$lm_ocagents" 2>/dev/null; then
      if command -v python3 >/dev/null 2>&1; then
        python3 - "$lm_ocagents" >"$lm_ocpins" <<'PYEOF'
import json, sys
want = ["specifier", "planner", "orchestrator", "scout", "developer", "reviewer"]
try:
    agents = json.load(open(sys.argv[1]))
except Exception:
    agents = []
by = {a.get("id"): a for a in agents if isinstance(a, dict)}
for name in want:
    m = (by.get(name) or {}).get("model")
    if not m:
        print(f"{name}\tinherit")
    elif isinstance(m, str):
        print(f"{name}\t{m}")
    else:
        s = f"{m.get('providerID', '')}/{m.get('id', '')}"
        if m.get("variant"):
            s += f"#{m['variant']}"
        print(f"{name}\t{s}")
PYEOF
      elif command -v jq >/dev/null 2>&1; then
        jq -r '["specifier","planner","orchestrator","scout","developer","reviewer"][] as $id
          | ((.[] | select(.id == $id) | .model) // null) as $m
          | if $m == null then "\($id)\tinherit"
            elif ($m | type) == "string" then "\($id)\t\($m)"
            else "\($id)\t\($m.providerID)/\($m.id)\(if $m.variant then "#\($m.variant)" else "" end)"
            end' "$lm_ocagents" >"$lm_ocpins" 2>/dev/null
      else
        : >"$lm_ocpins"
        echo "  (install jq or python3 to show pins here, or run: opencode --standalone debug agents)"
      fi
      while read -r lm_agent lm_pin; do
        [ -n "$lm_agent" ] || continue
        case "$lm_agent" in specifier|planner|orchestrator|scout|developer|reviewer) ;; *) continue ;; esac
        if [ "$lm_pin" = inherit ]; then
          echo "  $lm_agent: inherit"
        elif grep -qxF -- "${lm_pin%%#*}" "$lm_oc"; then
          echo "  $lm_agent: $lm_pin"
        else
          echo "  $lm_agent: $lm_pin  UNKNOWN MODEL (not in 'opencode models')"; lm_status=1
        fi
      done <"$lm_ocpins"
    else
      echo "  could not resolve agents for $lm_proj (invalid opencode config there?); run: (cd \"$lm_proj\" && opencode --standalone debug agents)"
    fi
  else
    echo "  skipped (opencode unavailable or 'opencode models' failed)."
  fi

  echo "== Pi: available models (pin format: provider/id[:thinking]) =="
  lm_have_pi=1
  if command -v pi >/dev/null 2>&1; then
    if pi --list-models >"$lm_piraw" 2>/dev/null; then
      awk 'NR>1 && NF>=2 {print $1"/"$2}' "$lm_piraw" >"$lm_piids"
      awk 'NR>1 && NF>=2 {print $1"/"$2"   (context "$3", thinking "$5")"}' "$lm_piraw" >"$lm_pidisp"
      if [ -s "$lm_pidisp" ]; then
        if [ -n "$lm_search" ]; then
          grep -F -- "$lm_search" "$lm_pidisp" || echo "  (no models matching '$lm_search'; try: pi --list-models)"
        else
          cat "$lm_pidisp"
        fi
      else
        echo "  (pi --list-models returned nothing parseable; run it directly.)"; cat "$lm_piraw"
      fi
    else
      lm_have_pi=0; echo "  'pi --list-models' failed - run it directly to see why."
    fi
  else
    lm_have_pi=0; echo "  pi not found - skipped."
  fi

  echo "== Pi: configured pins (project $lm_proj/.pi/agent-models.json wins over ~/.agents/agent-models.json) =="
  if [ "$lm_have_pi" = 1 ]; then
    for lm_agent in $ALL_AGENTS; do
      lm_p=$(pi_model "$lm_proj/.pi/agent-models.json" "$lm_agent")
      lm_g=$(pi_model "$HOME/.agents/agent-models.json" "$lm_agent")
      lm_pin=$lm_g; lm_src="global"
      if [ -n "$lm_p" ]; then lm_pin=$lm_p; lm_src="project"; fi
      lm_note=""
      case "$lm_agent" in specifier|planner|orchestrator) lm_note=" (ignored by Pi: no primaries installed)" ;; esac
      if [ -z "$lm_pin" ]; then
        echo "  $lm_agent: inherit$lm_note"
      elif grep -qxF -- "$(lm_strip_thinking "$lm_pin")" "$lm_piids"; then
        echo "  $lm_agent: $lm_pin ($lm_src)$lm_note"
      else
        echo "  $lm_agent: $lm_pin ($lm_src) UNKNOWN MODEL (not in 'pi --list-models')$lm_note"; lm_status=1
      fi
    done
  else
    echo "  skipped (pi unavailable) - pins not validated."
  fi

  echo "To pin: OpenCode - agents.<id>.model in ~/.config/opencode/opencode.jsonc (global) or <project>/.opencode/opencode.jsonc; Pi - agent-models.json, then ./install.sh [--project DIR]. See README 'Per-agent models'."
  return $lm_status
}

# --- args ---
LIST_MODE=""; PROJECT_DIR=""; SEARCH=""
while [ $# -gt 0 ]; do
  case "$1" in
    --list-models) LIST_MODE=1; shift ;;
    --project)
      [ -n "${2:-}" ] && [ -d "$2" ] || { echo "usage: $0 [--list-models] [--project <existing-dir>] [search]" >&2; exit 2; }
      PROJECT_DIR=$(cd "$2" && pwd); shift 2 ;;
    --) shift; [ $# -eq 0 ] || { SEARCH=$1; shift; } ;;
    -*) echo "usage: $0 [--list-models] [--project <existing-dir>] [search]" >&2; exit 2 ;;
    *) SEARCH=$1; shift ;;
  esac
done

if [ -n "$LIST_MODE" ]; then
  list_models "${PROJECT_DIR:-$PWD}" "$SEARCH"
  exit $?
fi

if [ -n "$PROJECT_DIR" ]; then
  PDIR=$PROJECT_DIR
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
# OpenCode: real directory with symlinked files (it does not follow symlinked
# directories)
mkdir -p ~/.config/opencode/agents
for f in "$ROOT/agents"/*.md; do ln -sf "$f" ~/.config/opencode/agents/; done
# Pi: real directory with selected subagent symlinks (do not expose OpenCode
# primaries). specifier.md/planner.md/orchestrator.md are OpenCode primary
# agents; Pi uses prompts+skills and only needs scout/developer/reviewer as
# subagents.
PI_AGENTS_DIR=~/.pi/agent/agents
if [ -L "$PI_AGENTS_DIR" ]; then
  rm -f "$PI_AGENTS_DIR"
fi
mkdir -p "$PI_AGENTS_DIR"
# Pinned Pi agents are rendered real files
# (`model:` injected into a copy of the canonical file);
# unpinned agents stay symlinks.
# Re-run ./install.sh after editing pins.
# Installed copies are generated - do not hand-edit them.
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
# Stale symlinks from the pre-spec workflow
# (renamed files are not cleaned by the glob loops below).
rm -f ~/.config/opencode/agents/researcher.md ~/.config/opencode/commands/research.md ~/.pi/agent/prompts/research.md ~/.agents/skills/research

# --- skills ---
# Both Pi and OpenCode scan ~/.agents/skills natively
# (they follow symlinked directories),
# so link each skill directory individually.
# This works whether or not ~/.agents already exists as a real directory
# (e.g. holding other skills).
if [ "$ROOT" != "$HOME/.agents" ]; then
  mkdir -p ~/.agents/skills
  for d in "$ROOT"/skills/*/; do
    [ -f "$d/SKILL.md" ] || continue
    ln -sfn "${d%/}" ~/.agents/skills/
  done
fi

# --- workflows (durable-subagents scripts) ---
# Canonical absolute location (~/.agents/workflows/plan-scouts.js) that the
# Pi spec/plan prompts and skills pass to durable-subagents' `workflow:`.
# DSA resolves `workflow:` against the project cwd (no `~` expansion, no
# search path), so skills must use this absolute path, never a repo-relative
# guess. Skipped when the repo itself is ~/.agents (already canonical there).
if [ "$ROOT" != "$HOME/.agents" ]; then
  mkdir -p ~/.agents/workflows
  for f in "$ROOT"/workflows/*.js; do ln -sf "$f" ~/.agents/workflows/; done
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
echo "Find models to pin:  opencode models | grep '^<provider>/'   |   pi --list-models [search]   |   $0 --list-models (lists models, shows + validates pins)"
echo "Pi model pins (if any) were rendered from $PI_PINS; edit it and re-run to change them. OpenCode pins: agents.<id>.model in opencode.jsonc (see README 'Per-agent models')."
