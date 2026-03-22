# OPC Self-Optimization Protocol

This protocol turns the repository into a self-improving one-person-company operating system.

## Core contract

1. Work inside this repository only.
2. Make one focused change per iteration.
3. Measure improvement mechanically with `sh scripts/autoresearch-metric.sh`.
4. Protect the system with `make smoke`.
5. Prefer shipping concrete business capability over adding planning text.
6. Treat git history and `.autoresearch/results.tsv` as the loop's memory.
7. Bias the loop toward revenue, delivery quality, and founder time saved.

## Scope priorities

Prioritize work in this order unless the live focus helper says otherwise:

1. Revenue throughput improvements
2. Delivery and follow-up reliability
3. Founder leverage through automation and reuse
4. Loop automation and better self-steering
5. Documentation only when it unlocks one of the above

## Workflow modes

- `improve`
  - Default mode. Raise the metric with one business-facing change.
- `debug`
  - Investigate a broken workflow, stale assumption, or mechanical regression.
- `fix`
  - Clear one failing build/test/guard issue without broad refactors.
- `security`
  - Audit data handling, connector boundaries, or risky automation behavior.
- `ship`
  - Prepare a clean handoff by verifying readiness and logging the result.

## Iteration shape

1. Review repo state, recent results, and current focus.
2. Pick one small change that fits the active mode.
3. Implement it.
4. Run verify and guard.
5. Summarize baseline, result, keep/discard recommendation, and next likely move.

## Anti-patterns

- Do not make unrelated multi-file experiments in one iteration.
- Do not keep changes that fail the guard.
- Do not claim business improvement without changing a real operating surface.
- Do not depend on the external skill directory for runtime decisions.
