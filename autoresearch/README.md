# OPC Autoresearch Module

This directory keeps the one-person-company self-optimization contract in-tree
so the loop has a single, stable protocol source instead of an external skill bundle.

## What lives here

- `protocol.md`
  - The core OPC self-optimization contract: scope priorities, iteration shape, anti-patterns.
- `workflows.md`
  - Named loop modes: improve, debug, fix, security, ship.

## Why it exists

Keeping the protocol in-tree lets `scripts/autoresearch-loop.sh` consume a single
local source without depending on a nested standalone repo. Every iteration can
reference the same contract and workflows without network access.

## Integration points

- `scripts/autoresearch-module.sh`
  - Emits protocol text for the loop prompt or prints a human-readable summary.
- `scripts/autoresearch-loop.sh`
  - Reads the module prompt block before launching the agent.
- `make autoresearch-status`
  - Quick way to inspect the current metric, focus, and last decision.
