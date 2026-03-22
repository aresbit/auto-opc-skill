#!/usr/bin/env sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
KIT_ROOT_DIR="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
ROOT_DIR="${AUTORESEARCH_ROOT_DIR:-$KIT_ROOT_DIR}"
ROOT_DIR="$(CDPATH= cd -- "$ROOT_DIR" 2>/dev/null && pwd || printf '%s\n' "$ROOT_DIR")"

SCRIPTS_DIR="${AUTORESEARCH_SCRIPTS_DIR:-$SCRIPT_DIR}"
AUTORESEARCH_MODULE_DIR="${AUTORESEARCH_MODULE_DIR:-$KIT_ROOT_DIR/autoresearch}"
RESULTS_DIR="${AUTORESEARCH_RESULTS_DIR:-$ROOT_DIR/.autoresearch}"

PROGRAM_FILE="${AUTORESEARCH_PROGRAM_FILE:-$ROOT_DIR/program.md}"
RUNBOOK_FILE="${AUTORESEARCH_RUNBOOK_FILE:-$ROOT_DIR/docs/autoresearch-runbook.md}"
EXT_ARCH_FILE="${AUTORESEARCH_EXT_ARCH_FILE:-$ROOT_DIR/docs/extension-architecture.md}"
UI_DESIGN_FILE="${AUTORESEARCH_UI_DESIGN_FILE:-$ROOT_DIR/docs/ui-tui-design.md}"
README_FILE="${AUTORESEARCH_README_FILE:-$ROOT_DIR/README.md}"
PROTOCOL_FILE="${AUTORESEARCH_PROTOCOL_FILE:-$AUTORESEARCH_MODULE_DIR/protocol.md}"
WORKFLOWS_FILE="${AUTORESEARCH_WORKFLOWS_FILE:-$AUTORESEARCH_MODULE_DIR/workflows.md}"

autoresearch_script_path() {
  printf '%s\n' "$SCRIPTS_DIR/$1"
}

run_autoresearch_script() {
  script_name="$1"
  shift
  sh "$(autoresearch_script_path "$script_name")" "$@"
}

has_autoresearch_script() {
  [ -f "$(autoresearch_script_path "$1")" ]
}
