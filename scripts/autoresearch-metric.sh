#!/usr/bin/env sh
set -eu

. "$(dirname -- "$0")/autoresearch-env.sh"
cd "$ROOT_DIR"

score=0

add_if_file() {
  file="$1"
  points="$2"
  if [ -f "$file" ]; then
    score=$((score + points))
  fi
}

add_if_dir() {
  dir="$1"
  points="$2"
  if [ -d "$dir" ]; then
    score=$((score + points))
  fi
}

add_if_rg() {
  pattern="$1"
  file="$2"
  points="$3"
  if [ -f "$file" ] && rg -q -- "$pattern" "$file"; then
    score=$((score + points))
  fi
}

if make -s smoke >/dev/null 2>&1; then
  score=$((score + 25))
fi

add_if_file "$PROGRAM_FILE" 10
add_if_rg 'Current Monetization Model|Revenue throughput|Founder leverage|Current Bottlenecks' "$PROGRAM_FILE" 15

add_if_file "SKILL.md" 10
add_if_rg 'one-person company|revenue|autoresearch loop|Pipeline' "SKILL.md" 15

add_if_file "references/opc-autoresearch.md" 5
add_if_rg 'lead capture|proposal|follow-up|time saved' "references/opc-autoresearch.md" 10

add_if_dir "assets/templates" 5
add_if_file "assets/templates/home.md" 5
add_if_file "assets/templates/memory.md" 5
add_if_file "assets/templates/pipeline.md" 5
add_if_file "assets/templates/action-tracker.md" 5
add_if_file "assets/templates/decision-log.md" 5
add_if_file "assets/templates/call-note.md" 5

add_if_rg 'Revenue Snapshot|Current pipeline value|Biggest bottleneck' "assets/templates/home.md" 10
add_if_rg 'Pricing:|Target customer:|Revenue target:|Leads go to:' "assets/templates/memory.md" 10
add_if_rg 'Lead \| Stage \| Offer \| Value \| Next Step' "assets/templates/pipeline.md" 10

add_if_file "autoresearch/protocol.md" 5
add_if_file "autoresearch/workflows.md" 5
add_if_rg 'revenue|Founder leverage|business capability' "autoresearch/protocol.md" 10
add_if_rg 'time leverage|business-system|connector access' "autoresearch/workflows.md" 10

add_if_file "scripts/autoresearch-focus.sh" 5
add_if_file "scripts/autoresearch-next.sh" 5
add_if_file "scripts/autoresearch-decision.sh" 5
add_if_rg 'revenue-foundation|pipeline-system|delivery-followup|ingestion-automation' "scripts/autoresearch-focus.sh" 10
add_if_rg 'business-facing|pipeline|delivery-followup|loop-alignment' "scripts/autoresearch-next.sh" 10
add_if_rg 'business-oriented metric' "scripts/autoresearch-decision.sh" 5

add_if_dir "imported-claude-skills/fetch-skill" 5
add_if_file "imported-claude-skills/fetch-skill/scripts/fetch.py" 5

printf '%s\n' "$score"
