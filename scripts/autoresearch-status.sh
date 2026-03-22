#!/usr/bin/env sh
set -eu

. "$(dirname -- "$0")/autoresearch-env.sh"
cd "$ROOT_DIR"

RESULTS_FILE="$RESULTS_DIR/results.tsv"
NEXT_FOCUS_FILE="$RESULTS_DIR/next-focus.txt"
NEXT_BRIEF_FILE="$RESULTS_DIR/next-brief.txt"
MODULE_SUMMARY_FILE="$RESULTS_DIR/module.txt"
HISTORY_SNAPSHOT_FILE="$RESULTS_DIR/history.txt"
DOCTOR_SNAPSHOT_FILE="$RESULTS_DIR/doctor.txt"
RUBRIC_SNAPSHOT_FILE="$RESULTS_DIR/rubric.txt"
DECISION_SNAPSHOT_FILE="$RESULTS_DIR/decision.txt"
CAPABILITIES_SNAPSHOT_FILE="$RESULTS_DIR/capabilities.txt"
PRIORITY_SNAPSHOT_FILE="$RESULTS_DIR/priority.txt"
MEMORY_SNAPSHOT_FILE="$RESULTS_DIR/memory.txt"
BASELINE_OVERRIDE=""
PRINT_KV=0
PRINT_JSON=0
GET_KEY=""

usage() {
  cat <<'USAGE'
Usage: scripts/autoresearch-status.sh [--baseline VALUE] [--kv] [--json] [--get KEY]
USAGE
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --baseline)
      BASELINE_OVERRIDE="${2:-}"
      shift 2
      ;;
    --kv)
      PRINT_KV=1
      shift
      ;;
    --json)
      PRINT_JSON=1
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
if [ "$PRINT_JSON" -eq 1 ] && [ -n "$GET_KEY" ]; then
  printf '%s\n' '--json and --get are mutually exclusive' >&2
  exit 1
fi
if [ "$PRINT_JSON" -eq 1 ] && [ "$PRINT_KV" -eq 1 ]; then
  printf '%s\n' '--json and --kv are mutually exclusive' >&2
  exit 1
fi

metric_value() {
  if [ -n "$BASELINE_OVERRIDE" ]; then
    printf '%s\n' "$BASELINE_OVERRIDE"
  else
    run_autoresearch_script "autoresearch-metric.sh"
  fi
}

worktree_state() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
    printf '%s\n' 'not-git'
    return
  }

  if [ -n "$(git status --porcelain)" ]; then
    printf '%s\n' 'dirty'
  else
    printf '%s\n' 'clean'
  fi
}

best_recorded_metric() {
  if [ ! -f "$RESULTS_FILE" ]; then
    printf '%s\n' 'none'
    return
  fi

  best="$(awk -F '\t' '
    NR == 1 { next }
    $4 ~ /^[0-9]+$/ {
      if ($4 > max) {
        max = $4
      }
    }
    END {
      if (max == "") {
        print "none"
      } else {
        print max
      }
    }
  ' "$RESULTS_FILE")"
  printf '%s\n' "$best"
}

last_result_summary() {
  if [ ! -f "$RESULTS_FILE" ]; then
    printf '%s\n' 'none yet'
    return
  fi

  awk -F '\t' '
    NR == 1 { next }
    { last = $0 }
    END {
      if (last == "") {
        print "none yet"
        exit
      }
      split(last, fields, "\t")
      note = fields[8]
      if (note == "") {
        note = "n/a"
      }
      printf "iteration %s status=%s guard=%s metric=%s note=%s",
        fields[2], fields[5], fields[6], fields[4], note
    }
  ' "$RESULTS_FILE"
}

last_result_line() {
  if [ ! -f "$RESULTS_FILE" ]; then
    return 1
  fi
  awk -F '\t' 'NR > 1 { last = $0 } END { if (last != "") print last }' "$RESULTS_FILE"
}

focus_key() {
  if has_autoresearch_script "autoresearch-focus.sh"; then
    run_autoresearch_script "autoresearch-focus.sh" --key
  else
    printf '%s\n' 'autoresearch-automation'
  fi
}

print_status_kv() {
  last_line="$(last_result_line || true)"
  if [ -z "$last_line" ]; then
    last_iteration="0"
    last_status="none"
    last_guard="none"
    last_metric="$metric_now"
    last_baseline="$metric_now"
    last_delta="0"
    decision_recommend="discard"
  else
    last_iteration="$(printf '%s\n' "$last_line" | awk -F '\t' '{ print $2 }')"
    last_baseline="$(printf '%s\n' "$last_line" | awk -F '\t' '{ print $3 }')"
    last_metric="$(printf '%s\n' "$last_line" | awk -F '\t' '{ print $4 }')"
    last_status="$(printf '%s\n' "$last_line" | awk -F '\t' '{ print $5 }')"
    last_guard="$(printf '%s\n' "$last_line" | awk -F '\t' '{ print $6 }')"
    last_delta="$((last_metric - last_baseline))"
    if [ "$last_guard" = "pass" ] && [ "$last_delta" -gt 0 ]; then
      decision_recommend="keep"
    else
      decision_recommend="discard"
    fi
  fi

  decision_confidence="low"
  if [ "$last_guard" = "pass" ] && [ "$last_delta" -ge 10 ]; then
    decision_confidence="high"
  elif [ "$last_guard" = "pass" ] && [ "$last_delta" -gt 0 ]; then
    decision_confidence="medium"
  fi

  next_action="discard"
  if [ "$decision_recommend" = "keep" ] && [ "$decision_confidence" = "high" ]; then
    next_action="keep"
  elif [ "$decision_recommend" = "keep" ] && [ "$decision_confidence" = "medium" ]; then
    next_action="keep-review"
  fi

  action_reason="no-metric-gain-or-guard-fail"
  if [ "$next_action" = "keep" ]; then
    action_reason="guard-pass-delta-ge-10"
  elif [ "$next_action" = "keep-review" ]; then
    action_reason="guard-pass-delta-gt-0"
  elif [ "$worktree_now" = "dirty" ]; then
    action_reason="dirty-worktree-observe-only"
  fi

  decision_score="20"
  if [ "$decision_confidence" = "high" ]; then
    decision_score="90"
  elif [ "$decision_confidence" = "medium" ]; then
    decision_score="65"
  elif [ "$decision_confidence" = "low" ]; then
    decision_score="35"
  fi
  if [ "$next_action" = "discard" ]; then
    decision_score="20"
  fi
  if [ "$worktree_now" = "dirty" ] && [ "$decision_score" -gt 80 ]; then
    decision_score="80"
  fi

  if [ "$worktree_now" = "clean" ]; then
    loop_safety="auto-keep-discard"
  else
    loop_safety="observe-only"
  fi


  workflow_mode="improve"
  workflow_reason="guard-pass-or-stable"
  workflow_bias="revenue-win"
  if [ "$last_guard" = "fail" ]; then
    workflow_mode="fix"
    workflow_reason="last-guard-failed"
    workflow_bias="stability-first"
  elif [ "$last_status" = "discard" ] && [ "$last_delta" -le 0 ]; then
    workflow_mode="debug"
    workflow_reason="no-metric-gain-or-discard-repeat"
    workflow_bias="angle-shift"
  fi

  printf 'metric=%s\n' "$metric_now"
  printf 'best_metric=%s\n' "$best_metric"
  printf 'worktree=%s\n' "$worktree_now"
  printf 'focus_key=%s\n' "$(focus_key)"
  printf 'last_iteration=%s\n' "$last_iteration"
  printf 'last_status=%s\n' "$last_status"
  printf 'last_guard=%s\n' "$last_guard"
  printf 'last_baseline=%s\n' "$last_baseline"
  printf 'last_metric=%s\n' "$last_metric"
  printf 'last_delta=%s\n' "$last_delta"
  printf 'loop_safety=%s\n' "$loop_safety"
  printf 'decision_recommend=%s\n' "$decision_recommend"
  printf 'decision_confidence=%s\n' "$decision_confidence"
  printf 'next_action=%s\n' "$next_action"
  printf 'action_reason=%s\n' "$action_reason"
  printf 'decision_score=%s\n' "$decision_score"
  printf 'workflow_mode=%s\n' "$workflow_mode"
  printf 'workflow_reason=%s\n' "$workflow_reason"
  printf 'workflow_bias=%s\n' "$workflow_bias"
}


get_status_value() {
  key="$1"
  print_status_kv | awk -F '=' -v key="$key" '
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

print_status_json() {
  print_status_kv | awk -F '=' '
    BEGIN {
      printf "{\n"
      first = 1
    }
    {
      key = $1
      value = substr($0, index($0, "=") + 1)
      gsub(/\\/, "\\\\", value)
      gsub(/"/, "\\\"", value)
      if (!first) {
        printf ",\n"
      }
      printf "  \"%s\": \"%s\"", key, value
      first = 0
    }
    END {
      printf "\n}\n"
    }
  '
}

plugin_inventory_block() {
  imported_skill_count="0"
  template_count="0"
  fetch_helpers="0"
  if [ -d "imported-claude-skills" ]; then
    imported_skill_count="$(find imported-claude-skills -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
  fi
  if [ -d "assets/templates" ]; then
    template_count="$(find assets/templates -maxdepth 1 -type f | wc -l | tr -d ' ')"
  fi
  if [ -d "imported-claude-skills/fetch-skill/scripts" ]; then
    fetch_helpers="$(find imported-claude-skills/fetch-skill/scripts -maxdepth 1 -type f | wc -l | tr -d ' ')"
  fi
  cat <<EOF_PLUGINS
Autoresearch operating assets:
Imported skills: $imported_skill_count
Vault templates: $template_count
Fetch helpers: $fetch_helpers
EOF_PLUGINS
}

current_focus() {
  if [ -s "$NEXT_FOCUS_FILE" ]; then
    cat "$NEXT_FOCUS_FILE"
  elif has_autoresearch_script "autoresearch-focus.sh"; then
    run_autoresearch_script "autoresearch-focus.sh"
  else
    cat <<'EOF_FOCUS'
Focus area: autoresearch automation
Why now: no adaptive focus helper is available yet.
Suggested move: ship a self-driving loop improvement rather than more planning text.
EOF_FOCUS
  fi
}

module_summary() {
  if [ -s "$MODULE_SUMMARY_FILE" ]; then
    cat "$MODULE_SUMMARY_FILE"
  elif has_autoresearch_script "autoresearch-module.sh"; then
    run_autoresearch_script "autoresearch-module.sh" --summary
  fi
}

next_iteration_brief() {
  if [ -s "$NEXT_BRIEF_FILE" ]; then
    cat "$NEXT_BRIEF_FILE"
  elif has_autoresearch_script "autoresearch-next.sh"; then
    run_autoresearch_script "autoresearch-next.sh"
  fi
}

history_block() {
  if [ -s "$HISTORY_SNAPSHOT_FILE" ]; then
    cat "$HISTORY_SNAPSHOT_FILE"
  elif has_autoresearch_script "autoresearch-history.sh"; then
    run_autoresearch_script "autoresearch-history.sh"
  fi
}

doctor_block() {
  if [ -s "$DOCTOR_SNAPSHOT_FILE" ]; then
    cat "$DOCTOR_SNAPSHOT_FILE"
  elif has_autoresearch_script "autoresearch-doctor.sh"; then
    run_autoresearch_script "autoresearch-doctor.sh"
  fi
}

rubric_block() {
  if [ -s "$RUBRIC_SNAPSHOT_FILE" ]; then
    cat "$RUBRIC_SNAPSHOT_FILE"
  elif has_autoresearch_script "autoresearch-rubric.sh"; then
    run_autoresearch_script "autoresearch-rubric.sh"
  fi
}

capabilities_block() {
  if [ -s "$CAPABILITIES_SNAPSHOT_FILE" ]; then
    cat "$CAPABILITIES_SNAPSHOT_FILE"
  elif has_autoresearch_script "autoresearch-capabilities.sh"; then
    run_autoresearch_script "autoresearch-capabilities.sh"
  fi
}

priority_block() {
  if [ -s "$PRIORITY_SNAPSHOT_FILE" ]; then
    cat "$PRIORITY_SNAPSHOT_FILE"
  elif has_autoresearch_script "autoresearch-priority.sh"; then
    run_autoresearch_script "autoresearch-priority.sh"
  fi
}

memory_block() {
  if [ -s "$MEMORY_SNAPSHOT_FILE" ]; then
    cat "$MEMORY_SNAPSHOT_FILE"
  elif has_autoresearch_script "autoresearch-memory.sh"; then
    run_autoresearch_script "autoresearch-memory.sh"
  fi
}

last_decision_args() {
  if [ -n "$BASELINE_OVERRIDE" ]; then
    printf '%s\t%s\t%s\n' "$BASELINE_OVERRIDE" "$metric_now" "pass"
    return
  fi

  if [ ! -f "$RESULTS_FILE" ]; then
    printf '%s\t%s\t%s\n' "$metric_now" "$metric_now" "pass"
    return
  fi

  if ! awk -F '\t' 'NR > 1 { found = 1 } END { exit(found ? 0 : 1) }' "$RESULTS_FILE"; then
    printf '%s\t%s\t%s\n' "$metric_now" "$metric_now" "pass"
    return
  fi

  awk -F '\t' '
    NR == 1 { next }
    { last = $0 }
    END {
      split(last, f, "\t")
      guard = f[6]
      if (guard == "") guard = "pass"
      printf "%s\t%s\t%s\n", f[3], f[4], guard
    }
  ' "$RESULTS_FILE"
}

decision_block() {
  if [ -z "$BASELINE_OVERRIDE" ] && [ -s "$DECISION_SNAPSHOT_FILE" ]; then
    cat "$DECISION_SNAPSHOT_FILE"
    return
  fi

  if has_autoresearch_script "autoresearch-decision.sh"; then
    decision_args="$(last_decision_args)"
    decision_baseline="$(printf '%s\n' "$decision_args" | awk -F '\t' '{ print $1 }')"
    decision_metric="$(printf '%s\n' "$decision_args" | awk -F '\t' '{ print $2 }')"
    decision_guard="$(printf '%s\n' "$decision_args" | awk -F '\t' '{ print $3 }')"
    run_autoresearch_script "autoresearch-decision.sh" \
      --baseline "$decision_baseline" \
      --metric "$decision_metric" \
      --guard "$decision_guard"
  fi
}

metric_now="$(metric_value)"
worktree_now="$(worktree_state)"
best_metric="$(best_recorded_metric)"
last_result="$(last_result_summary)"
focus_block="$(current_focus)"

if [ "$PRINT_KV" -eq 1 ]; then
  print_status_kv
  exit 0
fi


if [ "$PRINT_JSON" -eq 1 ]; then
  print_status_json
  exit 0
fi
if [ -n "$GET_KEY" ]; then
  if ! get_status_value "$GET_KEY"; then
    printf 'unknown status key: %s\n' "$GET_KEY" >&2
    exit 1
  fi
  exit 0
fi

print_titled_block() {
  title="$1"
  block="$2"
  if [ -z "$block" ]; then
    return
  fi
  if printf '%s\n' "$block" | rg -q "^$title$"; then
    printf '%s\n' "$block"
  else
    printf '%s\n' "$title"
    printf '%s\n' "$block"
  fi
}

printf '%s\n' 'Autoresearch status snapshot:'
printf 'Current metric: %s\n' "$metric_now"
printf 'Best recorded metric: %s\n' "$best_metric"
printf 'Worktree state: %s\n' "$worktree_now"
if [ "$worktree_now" = "clean" ]; then
  printf '%s\n' 'Loop safety: auto keep/discard is available.'
elif [ "$worktree_now" = "dirty" ]; then
  printf '%s\n' 'Loop safety: auto keep/discard is blocked unless you accept observe-only mode with --allow-dirty.'
else
  printf '%s\n' 'Loop safety: git metadata unavailable.'
fi
printf 'Last recorded outcome: %s\n' "$last_result"
workflow_mode_now="$(get_status_value "workflow_mode" 2>/dev/null || printf 'improve')"
workflow_reason_now="$(get_status_value "workflow_reason" 2>/dev/null || printf 'guard-pass-or-stable')"
printf 'Suggested workflow mode: %s (%s)\n' "$workflow_mode_now" "$workflow_reason_now"
history="$(history_block)"
print_titled_block 'Autoresearch history:' "$history"
doctor="$(doctor_block)"
print_titled_block 'Autoresearch doctor:' "$doctor"
rubric="$(rubric_block)"
print_titled_block 'Autoresearch rubric:' "$rubric"
capabilities="$(capabilities_block)"
if [ -n "$capabilities" ]; then
  printf '%s\n' "$capabilities"
fi
priority="$(priority_block)"
if [ -n "$priority" ]; then
  printf '%s\n' "$priority"
fi
memory="$(memory_block)"
if [ -n "$memory" ]; then
  printf '%s\n' "$memory"
fi
plugins="$(plugin_inventory_block)"
if [ -n "$plugins" ]; then
  printf '%s\n' "$plugins"
fi
decision="$(decision_block)"
print_titled_block 'Autoresearch decision:' "$decision"
module_block="$(module_summary)"
if [ -n "$module_block" ]; then
  printf '%s\n' 'Active module:'
  printf '%s\n' "$module_block"
fi
printf '%s\n' 'Current focus recommendation:'
printf '%s\n' "$focus_block"
next_brief="$(next_iteration_brief)"
if [ -n "$next_brief" ]; then
  printf '%s\n' "$next_brief"
fi
