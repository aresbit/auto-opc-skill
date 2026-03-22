#!/usr/bin/env sh
set -eu

. "$(dirname -- "$0")/autoresearch-env.sh"
cd "$ROOT_DIR"

focus_key() {
  if has_autoresearch_script "autoresearch-focus.sh"; then
    run_autoresearch_script "autoresearch-focus.sh" --key
  else
    printf '%s\n' 'autoresearch-automation'
  fi
}

emit_board() {
  case "$(focus_key)" in
    revenue-foundation)
      cat <<'EOF'
Autoresearch priority:
1. revenue model clarity
2. pipeline hygiene
3. autoresearch automation
EOF
      ;;
    pipeline-system)
      cat <<'EOF'
Autoresearch priority:
1. pipeline tracking
2. follow-up templates
3. autoresearch automation
EOF
      ;;
    delivery-followup)
      cat <<'EOF'
Autoresearch priority:
1. call-to-action capture
2. decision logging
3. autoresearch automation
EOF
      ;;
    loop-alignment)
      cat <<'EOF'
Autoresearch priority:
1. business-oriented metrics
2. keep/discard discipline
3. autoresearch automation
EOF
      ;;
    ingestion-automation)
      cat <<'EOF'
Autoresearch priority:
1. fetch and transcript ingestion
2. vault writeback
3. autoresearch automation
EOF
      ;;
    *)
      cat <<'EOF'
Autoresearch priority:
1. autoresearch automation
2. pipeline system
3. delivery follow-up
EOF
      ;;
  esac
}

emit_board
