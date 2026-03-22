#!/usr/bin/env sh
set -eu

. "$(dirname -- "$0")/autoresearch-env.sh"
cd "$ROOT_DIR"

RESULTS_FILE="$RESULTS_DIR/results.tsv"
PRINT_KV=0
GET_KEY=""

usage() {
  cat <<'USAGE'
Usage: scripts/autoresearch-next.sh [--kv] [--get KEY]
USAGE
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --kv)
      PRINT_KV=1
      shift
      ;;
    --get)
      GET_KEY="${2:-}"
      shift 2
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

if [ "$PRINT_KV" -eq 1 ] && [ -n "$GET_KEY" ]; then
  printf '%s\n' '--kv and --get are mutually exclusive' >&2
  exit 1
fi

focus_key() {
  run_autoresearch_script "autoresearch-focus.sh" --key
}

focus_block() {
  run_autoresearch_script "autoresearch-focus.sh"
}

last_result_line() {
  if [ ! -f "$RESULTS_FILE" ]; then
    return 1
  fi

  awk -F '\t' 'NR > 1 { last = $0 } END { if (last != "") print last }' "$RESULTS_FILE"
}

recent_guard_failures() {
  if [ ! -f "$RESULTS_FILE" ]; then
    printf '0\n'
    return
  fi

  awk -F '\t' '
    NR == 1 { next }
    { lines[count++] = $0 }
    END {
      start = count - 3
      if (start < 0) start = 0
      fails = 0
      for (i = start; i < count; i++) {
        split(lines[i], fields, "\t")
        if (fields[6] == "fail") fails++
      }
      print fails
    }
  ' "$RESULTS_FILE"
}

recent_discards() {
  if [ ! -f "$RESULTS_FILE" ]; then
    printf '0\n'
    return
  fi

  awk -F '\t' '
    NR == 1 { next }
    { lines[count++] = $0 }
    END {
      start = count - 3
      if (start < 0) start = 0
      discards = 0
      for (i = start; i < count; i++) {
        split(lines[i], fields, "\t")
        if (fields[5] == "discard") discards++
      }
      print discards
    }
  ' "$RESULTS_FILE"
}

mode_key() {
  if [ "$(recent_guard_failures)" -gt 0 ]; then
    printf '%s\n' 'guard-recovery'
    return
  fi

  if [ "$(recent_discards)" -ge 2 ]; then
    printf '%s\n' 'escape-repeat'
    return
  fi

  printf '%s\n' 'safe-advance'
}

touch_targets() {
  case "$(focus_key)" in
    revenue-foundation)
      printf '%s\n' 'program.md'
      printf '%s\n' 'assets/templates/home.md'
      printf '%s\n' 'assets/templates/memory.md'
      ;;
    pipeline-system)
      printf '%s\n' 'assets/templates/pipeline.md'
      printf '%s\n' 'assets/templates/client-roster.md'
      printf '%s\n' 'assets/templates/client-note.md'
      ;;
    delivery-followup)
      printf '%s\n' 'assets/templates/call-note.md'
      printf '%s\n' 'assets/templates/action-tracker.md'
      printf '%s\n' 'assets/templates/decision-log.md'
      ;;
    loop-alignment)
      printf '%s\n' 'autoresearch/protocol.md'
      printf '%s\n' 'autoresearch/workflows.md'
      printf '%s\n' 'scripts/autoresearch-metric.sh'
      ;;
    ingestion-automation)
      printf '%s\n' 'imported-claude-skills/fetch-skill/SKILL.md'
      printf '%s\n' 'imported-claude-skills/fetch-skill/scripts/fetch.py'
      printf '%s\n' 'references/fraser-cottrell-system.md'
      ;;
    *)
      printf '%s\n' 'scripts/autoresearch-loop.sh'
      printf '%s\n' 'scripts/autoresearch-status.sh'
      printf '%s\n' 'scripts/autoresearch-metric.sh'
      ;;
  esac
}

mode_reason() {
  mode="$(mode_key)"
  case "$mode" in
    guard-recovery)
      printf '%s\n' 'Recent iterations hit the guard, so the next move should reduce regression risk before chasing new capability.'
      ;;
    escape-repeat)
      printf '%s\n' 'Recent iterations were discarded without business-oriented metric gain, so the loop should change attack angle instead of retrying the same move.'
      ;;
    *)
      printf '%s\n' 'The loop is stable enough to keep advancing along the current focus recommendation with one small business-facing change.'
      ;;
  esac
}

last_outcome() {
  line="$(last_result_line || true)"
  if [ -z "$line" ]; then
    printf '%s\n' 'none yet'
    return
  fi

  printf '%s\n' "$line" | awk -F '\t' '{
    note = $8
    if (note == "") note = "n/a"
    printf "iteration %s status=%s guard=%s metric=%s note=%s",
      $2, $5, $6, $4, note
  }'
}

recent_metric_delta() {
  line="$(last_result_line || true)"
  if [ -z "$line" ]; then
    printf '%s\n' 'n/a'
    return
  fi

  printf '%s\n' "$line" | awk -F '\t' '{
    baseline = $3 + 0
    metric = $4 + 0
    delta = metric - baseline
    if (delta >= 0) {
      printf "+%d", delta
    } else {
      printf "%d", delta
    }
  }'
}

print_brief() {
  current_mode="$(mode_key)"
  printf '%s\n' 'Next iteration brief:'
  printf 'Mode: %s\n' "$current_mode"
  printf 'Focus key: %s\n' "$(focus_key)"
  printf 'Why this move: %s\n' "$(mode_reason)"
  printf 'Last outcome: %s\n' "$(last_outcome)"
  printf 'Last metric delta: %s\n' "$(recent_metric_delta)"
  printf '%s\n' 'Touch first:'
  touch_targets | sed 's/^/- /'
  printf '%s\n' 'Verify:'
  metric_script="$(autoresearch_script_path "autoresearch-metric.sh")"
  printf '%s\n' "- sh $metric_script"
  printf '%s\n' 'Guard:'
  printf '%s\n' '- make smoke'
  if [ "$current_mode" = "escape-repeat" ]; then
    printf '%s\n' 'Avoid:'
    printf '%s\n' '- repeating the same kind of change that just failed to raise the metric'
  fi
}

print_brief_kv() {
  current_mode="$(mode_key)"
  printf 'mode=%s\n' "$current_mode"
  printf 'focus_key=%s\n' "$(focus_key)"
  printf 'mode_reason=%s\n' "$(mode_reason)"
  printf 'last_outcome=%s\n' "$(last_outcome)"
  printf 'last_metric_delta=%s\n' "$(recent_metric_delta)"
}

get_status_value() {
  key="$1"
  print_brief_kv | awk -F '=' -v key="$key" '
    $1 == key {
      print substr($0, index($0, "=") + 1)
      found = 1
      exit
    }
    END {
      if (!found) {
        exit 1
      }
    }
  '
}

if [ "$PRINT_KV" -eq 1 ]; then
  print_brief_kv
  exit 0
fi

if [ -n "$GET_KEY" ]; then
  if ! get_status_value "$GET_KEY"; then
    printf 'unknown next key: %s\n' "$GET_KEY" >&2
    exit 1
  fi
  exit 0
fi

print_brief
