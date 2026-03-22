#!/usr/bin/env sh
set -eu

. "$(dirname -- "$0")/autoresearch-env.sh"
cd "$ROOT_DIR"

cap_line() {
  key="$1"
  label="$2"
  pattern="$3"
  shift 3
  if rg -q -- "$pattern" "$@"; then
    printf 'PASS %s %s\n' "$key" "$label"
  else
    printf 'MISS %s %s\n' "$key" "$label"
  fi
}

printf '%s\n' 'Autoresearch capabilities:'
cap_line mem   "founder memory system" 'Memory file|markdown vault|Obsidian|persistent' \
  SKILL.md references/fraser-cottrell-system.md "$PROGRAM_FILE"
cap_line pipe  "pipeline and monetization" 'Pipeline|Revenue|Pricing|Current Monetization Model|Value' \
  assets/templates/pipeline.md assets/templates/home.md assets/templates/memory.md "$PROGRAM_FILE"
cap_line ops   "action and decision routing" 'Action Tracker|Decision Log|Routing Rules|Follow-up' \
  SKILL.md assets/templates/action-tracker.md assets/templates/decision-log.md assets/templates/call-note.md
cap_line loop  "autoresearch loop alignment" 'business-facing|one-person-company|revenue|founder leverage' \
  autoresearch/protocol.md autoresearch/workflows.md scripts/autoresearch-metric.sh
cap_line fetch "content ingestion path" 'fetch-skill|FxTwitter|Jina|wechat|Unified content fetcher' \
  imported-claude-skills/fetch-skill/SKILL.md imported-claude-skills/fetch-skill/scripts/fetch.py
