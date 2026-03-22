# OPC Autoresearch Workflows

## improve

Use for normal business-system improvement.

- Goal: raise the mechanical metric
- Bias: revenue, clarity, and time leverage wins
- Output: one keep/discard recommendation

## debug

Use when there is a broken workflow, stale guidance, or a repeated discard pattern.

- Goal: remove one reproduced failure
- Bias: root cause over workaround
- Output: concise bug summary with evidence

## fix

Use when build, smoke, or other mechanical checks are red.

- Goal: restore a healthy baseline
- Bias: smallest safe repair
- Output: restored verify/guard status

## security

Use when auditing connector access, automation boundaries, or risky data flows.

- Goal: find one real security issue or hardening gap
- Bias: code evidence, not theory
- Output: severity, location, mitigation

## ship

Use when the loop should package work for human review, release, or reuse.

- Goal: make readiness explicit
- Bias: checklist discipline
- Output: readiness summary and blockers
