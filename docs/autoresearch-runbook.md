# Autoresearch Runbook

## Purpose

- This runbook explains how to operate the local autoresearch loop for the one-person-company skill.

## Standard Cycle

1. Update `program.md` if the business goal or bottleneck changed.
2. Check `sh scripts/autoresearch-status.sh`.
3. Review `sh scripts/autoresearch-next.sh`.
4. Inspect `sh scripts/autoresearch-loop.sh --print-prompt`.
5. Run a real iteration only when the proposed move matches the current business bottleneck.
6. Keep or discard changes based on `sh scripts/autoresearch-decision.sh`.

## Guardrails

- Use `make smoke` before trusting a loop result.
- Do not let the loop optimize only for documentation churn.
- Prefer improvements that strengthen monetization, follow-up, or founder leverage.
