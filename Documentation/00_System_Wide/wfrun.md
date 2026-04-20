# wfrun — Environment + Automation Runner

## Overview

`wfrun` is the system-wide workflow command.

It is now the primary flow (instead of standalone `expenvs` usage):

- detects the project root from where you call it
- prompts for environment (`local` or `prod`)
- loads env vars from `.env.local` / `.env.prod`
- scans `automation/` child directories for scripts
- shows a numbered list and runs the selected script

## Usage

From anywhere inside a project that has `automation/`:

```bash
wfrun
```

Then follow prompts:

1. Choose env (`local` or `prod`, default `local`)
2. Choose script number from the generated list

## Required Project Layout

```text
project/
├── .env.local
├── .env.prod
└── automation/
    ├── frontend/
    ├── local/
    └── ...
```

## Script Discovery

`wfrun` scans recursively under:

- `automation/*/**`

and lists all files it finds (numbered) for interactive execution.

## Script Execution Rules

- `*.sh` -> `bash`
- `*.py` -> `python3`
- `*.yml`, `*.yaml` -> `ansible-playbook`
- any other executable file -> run directly

## Environment Behavior

- `local` loads `.env.local`
- `prod` loads `.env.prod`
- missing env file exits with an error

Loaded variables are exported so the selected script inherits them.

## Notes

- run from within a project tree (the command searches upward for `automation/`)
- the original caller directory is exposed to child scripts as `WFRUN_CALLER_DIR`
- if a script type is unsupported and not executable, `wfrun` exits with a clear error