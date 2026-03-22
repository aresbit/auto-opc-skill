# OPC Autoresearch

In this repository, `OPC` means one-person company.

The vault gives the assistant memory. The `autoresearch` scripts give it an execution loop. Both are required.

## Why the loop matters

Without a loop, the system becomes a well-organized archive. It may remember everything and still fail to increase revenue.

The local scripts solve a different problem:

- `scripts/autoresearch-status.sh` turns the repo into a current state snapshot
- `scripts/autoresearch-next.sh` picks a next move based on recent outcomes
- `scripts/autoresearch-loop.sh` runs one focused iteration
- `scripts/autoresearch-metric.sh` provides a mechanical score
- `.autoresearch/results.tsv` becomes short-term memory for what worked

That loop should be aimed at business leverage, not only code quality.

## What to optimize

For a one-person company, the system should repeatedly search for improvements in:

- lead capture
- lead qualification
- response speed
- proposal generation
- follow-up consistency
- client delivery reliability
- retention and expansion signals
- founder time saved through automation

## Role of program.md

`program.md` is the bridge between business goals and the loop.

It should define:

- how the company makes money
- what constraints must not be violated
- which business bottlenecks matter right now
- what signals imply better monetization or leverage

If `program.md` is vague, the loop will optimize random activity.

## Recommended loop

1. Update `program.md` with the current monetization priorities.
2. Keep the vault current with calls, decisions, and actions.
3. Run `sh scripts/autoresearch-status.sh`.
4. Run `sh scripts/autoresearch-next.sh`.
5. Run `sh scripts/autoresearch-loop.sh --print-prompt` to inspect the next iteration.
6. Run a real loop iteration when the prompt is aligned with the business goal.
7. File the outcome into the vault so the business memory and loop memory stay aligned.

## Good loop targets

- improve proposal templates used in real sales work
- tighten transcript-to-action extraction for client calls
- improve dashboards that reveal blocked revenue
- automate repetitive founder coordination work
- reduce the time from meeting to next action

## Bad loop targets

- cosmetic note restructuring with no operating gain
- generic planning text with no measurable outcome
- adding automation that has no owner, trigger, or business use
