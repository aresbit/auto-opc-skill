# Autoresearch Kit

This directory is an exported copy of TED's local autoresearch tooling.

## Layout

- `scripts/`: loop, status, metric, refresh, focus, decision and helper scripts
- `autoresearch/`: protocol and workflow docs consumed by the scripts

## Default behavior

If you run the scripts directly from this kit, they analyze the sibling target repo
pointed to by `AUTORESEARCH_ROOT_DIR`.

Example:

```bash
AUTORESEARCH_ROOT_DIR=/path/to/your-project \
  sh /home/ares/yyscode/ted/../autoresearch-kit/scripts/autoresearch-status.sh
```

## Useful environment variables

- `AUTORESEARCH_ROOT_DIR`: target project root to analyze
- `AUTORESEARCH_PROGRAM_FILE`: override the planning document path
- `AUTORESEARCH_RESULTS_DIR`: override the results directory
- `AUTORESEARCH_PROTOCOL_FILE`: override the protocol document path
- `AUTORESEARCH_WORKFLOWS_FILE`: override the workflow document path
- `AUTORESEARCH_RUNBOOK_FILE`: override the runbook path
- `AUTORESEARCH_EXT_ARCH_FILE`: override the extension architecture doc path
- `AUTORESEARCH_UI_DESIGN_FILE`: override the UI design doc path
- `AUTORESEARCH_README_FILE`: override the repo README path

## Bootstrap suggestion

1. Copy or write a project-specific `program.md`
2. Ensure the target project has a working `make` and ideally `make smoke`
3. Run `autoresearch-status.sh` first
4. Run `autoresearch-refresh.sh` to materialize snapshots
5. Run `autoresearch-loop.sh --print-prompt` before enabling a real loop
