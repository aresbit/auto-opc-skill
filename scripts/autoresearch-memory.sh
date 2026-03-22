#!/usr/bin/env sh
set -eu

. "$(dirname -- "$0")/autoresearch-env.sh"
cd "$ROOT_DIR"

check_memory() {
  name="$1"
  path="$2"
  fallback="${3:-}"
  if [ -s "$path" ]; then
    printf 'PASS %s %s\n' "$name" "$path"
  elif [ -n "$fallback" ] && [ -f "$fallback" ]; then
    printf 'PASS %s %s (live)\n' "$name" "$fallback"
  else
    printf 'MISS %s %s\n' "$name" "$path"
  fi
}

printf '%s\n' 'Autoresearch memory:'
check_memory status "$RESULTS_DIR/status.txt" "$(autoresearch_script_path "autoresearch-status.sh")"
check_memory brief "$RESULTS_DIR/next-brief.txt" "$(autoresearch_script_path "autoresearch-next.sh")"
check_memory history "$RESULTS_DIR/history.txt" "$(autoresearch_script_path "autoresearch-history.sh")"
check_memory doctor "$RESULTS_DIR/doctor.txt" "$(autoresearch_script_path "autoresearch-doctor.sh")"
check_memory rubric "$RESULTS_DIR/rubric.txt" "$(autoresearch_script_path "autoresearch-rubric.sh")"
check_memory capabilities "$RESULTS_DIR/capabilities.txt" "$(autoresearch_script_path "autoresearch-capabilities.sh")"
check_memory priority "$RESULTS_DIR/priority.txt" "$(autoresearch_script_path "autoresearch-priority.sh")"
check_memory decision "$RESULTS_DIR/decision.txt" "$(autoresearch_script_path "autoresearch-decision.sh")"
