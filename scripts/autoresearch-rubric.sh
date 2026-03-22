#!/usr/bin/env sh
set -eu

. "$(dirname -- "$0")/autoresearch-env.sh"
cd "$ROOT_DIR"

check() {
  name="$1"
  shift
  if "$@"; then
    printf 'PASS %s\n' "$name"
  else
    printf 'FAIL %s\n' "$name"
  fi
}

printf '%s\n' 'Autoresearch rubric:'
check build make -s
check smoke sh -c 'make -s smoke >/dev/null 2>&1'
check module sh -c '[ -f "$1" ] && [ -f "$2" ] && [ -f "$3" ]' sh "$(autoresearch_script_path "autoresearch-module.sh")" "$PROTOCOL_FILE" "$WORKFLOWS_FILE"
check history sh -c '[ -f "$1" ]' sh "$(autoresearch_script_path "autoresearch-history.sh")"
check doctor sh -c '[ -f "$1" ]' sh "$(autoresearch_script_path "autoresearch-doctor.sh")"
check program sh -c 'test -f "$1"' sh "$PROGRAM_FILE"
check templates sh -c 'test -f assets/templates/memory.md && test -f assets/templates/pipeline.md && test -f assets/templates/call-note.md'
check focus-signals sh -c "rg -q 'revenue-foundation|pipeline-system|delivery-followup|loop-alignment|ingestion-automation|autoresearch-automation' \"\$1\"" sh "$(autoresearch_script_path "autoresearch-focus.sh")"
