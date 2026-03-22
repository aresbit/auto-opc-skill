# Auto OPC Skill

`auto-opc-skill` is a local skill package for building a one-person-company operating system around markdown files, assistant memory, and an in-repo autoresearch loop.

The repository combines three things:

- a skill definition in `SKILL.md`
- reusable vault templates in `assets/templates/`
- a shell-based autoresearch loop in `scripts/` and `autoresearch/`

## What The Project Does

The skill is designed for a solo operator who wants an assistant to:

- read a durable business memory before acting
- route notes, calls, actions, and decisions into stable markdown files
- keep a canonical pipeline and client record
- run a measured improvement loop against the business system itself

This is not a generic note-taking kit. The target outcome is better revenue throughput, tighter follow-up, lower founder overhead, and a system that improves over time.

## Repository Layout

- `SKILL.md`: primary operating instructions for the skill
- `assets/templates/`: templates for home, memory, pipeline, calls, actions, decisions, and session summaries
- `autoresearch/`: protocol and workflow definitions for the loop
- `scripts/`: status, next-step, metric, refresh, loop, and helper scripts
- `references/`: source notes and design rationale
- `program.md.template`: starter template for the business program document
- `example-program.opc.md`: example of a filled-out program

## Quick Start

1. Create `program.md` from `program.md.template`.
2. Review `SKILL.md` and adapt the templates in `assets/templates/` to the target business.
3. Run `make validate`.
4. Run `make smoke`.
5. Inspect the current loop state with `sh scripts/autoresearch-status.sh`.
6. Review the recommended next move with `sh scripts/autoresearch-next.sh`.
7. Print the loop prompt with `sh scripts/autoresearch-loop.sh --print-prompt` before running a real iteration.

## Running Against This Repo Or Another Repo

By default, the scripts operate against the current repository root. You can also point them at another compatible project with `AUTORESEARCH_ROOT_DIR`.

Example:

```bash
AUTORESEARCH_ROOT_DIR=/path/to/target-project \
  sh /home/ares/yyscode/auto-opc-skill/scripts/autoresearch-status.sh
```

## Useful Environment Variables

- `AUTORESEARCH_ROOT_DIR`: target project root to analyze
- `AUTORESEARCH_PROGRAM_FILE`: override the planning document path
- `AUTORESEARCH_RESULTS_DIR`: override the results directory
- `AUTORESEARCH_PROTOCOL_FILE`: override the protocol document path
- `AUTORESEARCH_WORKFLOWS_FILE`: override the workflow document path
- `AUTORESEARCH_RUNBOOK_FILE`: override the runbook path
- `AUTORESEARCH_EXT_ARCH_FILE`: override the extension architecture doc path
- `AUTORESEARCH_UI_DESIGN_FILE`: override the UI design doc path
- `AUTORESEARCH_README_FILE`: override the repo README path

## Core Commands

```bash
make validate
make smoke
make autoresearch-status
make autoresearch-next
sh scripts/autoresearch-loop.sh --print-prompt
```
