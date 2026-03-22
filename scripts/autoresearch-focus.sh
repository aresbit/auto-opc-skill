#!/usr/bin/env sh
set -eu

. "$(dirname -- "$0")/autoresearch-env.sh"
cd "$ROOT_DIR"

PRINT_KEY=0

usage() {
  cat <<'EOF'
Usage: scripts/autoresearch-focus.sh [--key]
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --key)
      PRINT_KEY=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

pick_focus() {
  if ! rg -q 'Revenue Snapshot|Pricing:|Revenue target:|Current Monetization Model' \
    "$PROGRAM_FILE" assets/templates/home.md assets/templates/memory.md 2>/dev/null; then
    printf '%s\n' 'revenue-foundation'
    return
  fi

  if ! rg -q '^# Pipeline|Lead \| Stage \| Offer \| Value' \
    assets/templates/pipeline.md assets/templates/client-roster.md 2>/dev/null; then
    printf '%s\n' 'pipeline-system'
    return
  fi

  if ! rg -q 'transcript|calls|Action Tracker|Decision Log|follow-up' \
    SKILL.md references/fraser-cottrell-system.md assets/templates/call-note.md 2>/dev/null; then
    printf '%s\n' 'delivery-followup'
    return
  fi

  if ! rg -q 'autoresearch loop|business|revenue|one-person-company' \
    SKILL.md autoresearch/protocol.md references/opc-autoresearch.md 2>/dev/null; then
    printf '%s\n' 'loop-alignment'
    return
  fi

  if ! rg -q 'transcript|ingestion|assistant files each item|meeting notes live under calls' \
    SKILL.md references/fraser-cottrell-system.md assets/templates/call-note.md 2>/dev/null; then
    printf '%s\n' 'ingestion-automation'
    return
  fi

  printf '%s\n' 'autoresearch-automation'
}

print_focus() {
  focus="$1"
  case "$focus" in
    revenue-foundation)
      cat <<'EOF'
Focus area: revenue foundation
Why now: the system is only useful if it clearly models pricing, monetization, targets, and the business bottleneck.
Suggested move: tighten the templates and program so the loop can reason about money instead of generic productivity.
EOF
      ;;
    pipeline-system)
      cat <<'EOF'
Focus area: pipeline system
Why now: a one-person company needs a canonical place for leads, stages, value, and next actions or the assistant cannot help with sales follow-through.
Suggested move: strengthen the pipeline templates and routing so every opportunity has an owner, value, and next step.
EOF
      ;;
    delivery-followup)
      cat <<'EOF'
Focus area: delivery and follow-up
Why now: client value compounds when calls reliably turn into summaries, decisions, and tracked next steps.
Suggested move: improve the transcript-to-action workflow or the templates that store those outputs.
EOF
      ;;
    loop-alignment)
      cat <<'EOF'
Focus area: loop alignment
Why now: the repository only self-improves when the autoresearch scripts evaluate business leverage instead of legacy editor assumptions.
Suggested move: upgrade the loop prompts, metrics, or decision rules so keep/discard logic matches the one-person-company goal.
EOF
      ;;
    ingestion-automation)
      cat <<'EOF'
Focus area: ingestion automation
Why now: fetch and transcript ingestion are the raw material for a durable operating memory, but the path is still only partially integrated.
Suggested move: connect transcript intake and note-routing rules into a repeatable in-repo workflow.
EOF
      ;;
    *)
      cat <<'EOF'
Focus area: autoresearch automation
Why now: the loop improves the business fastest when it can prioritize work from repo state instead of waiting for fresh human steering.
Suggested move: ship one mechanical improvement that helps the local loop choose, remember, or verify the next iteration automatically.
EOF
      ;;
  esac
}

focus_key="$(pick_focus)"
if [ "$PRINT_KEY" -eq 1 ]; then
  printf '%s\n' "$focus_key"
else
  print_focus "$focus_key"
fi
