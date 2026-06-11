# wfstart — Workflow Starter Command

## Where the shell command is saved

- Wrapper script: `/Users/sil/Documents/Work/00Utilities/scripts/00_workflow/shell_commands/wfstart`
- Python entrypoint: `/Users/sil/Documents/Work/00Utilities/scripts/00_workflow/wf_start_new.py`
- Typical global command setup: symlink wrapper to `~/bin/wfstart` (or another directory on `PATH`)

## What it does (current behavior)

`wfstart` is a thin shell wrapper that:

1. Resolves its own real path (so symlinked invocation works)
2. Computes workflow root (`.../scripts/00_workflow`)
3. Executes `python3 <root>/wf_start_new.py "$@"`

It does not change your shell CWD before launching Python.

## Usage

```bash
wfstart
wfstart arg1 arg2
```

## Notes

- Any command-line args are passed directly to `wf_start_new.py`
- Main workflow logic lives in the Python file, not in the shell wrapper