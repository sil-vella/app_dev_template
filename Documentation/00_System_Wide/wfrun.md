# wfrun — Environment + Automation Runner

## Where the shell command is saved

- Wrapper script: `/Users/sil/Documents/Work/00Utilities/scripts/00_workflow/shell_commands/wfrun`
- Typical global command setup: symlink wrapper to `~/bin/wfrun` (or another directory on `PATH`)

## What it does (current behavior)

`wfrun` is the interactive runner for project-local automation scripts.

From your current directory, it walks upward until it finds a folder containing `automation/`. That folder becomes `ROOT`.

Then it:

1. Prompts for environment (`local` or `prod`, default `local`)
2. Loads `ROOT/.env.local` or `ROOT/.env.prod`
3. Scans for runnable files under `ROOT/automation` (minimum depth 2)
4. Shows a numbered menu and runs the selected file

## Usage

```bash
wfrun
```

## Required project structure

```text
project/
├── .env.local
├── .env.prod
└── automation/
    ├── frontend/
    ├── local/
    └── ...
```

## Script execution rules

- `*.sh` -> `bash <script>`
- `*.py` -> `python3 <script>`
- `*.yml`, `*.yaml` -> `ansible-playbook <script>`
- other files -> executed directly only if executable

If the selected file is neither supported extension nor executable, `wfrun` exits with an error.

## Environment and process details

- Missing env file (`.env.local`/`.env.prod`) stops execution
- Vars from env file are exported before script selection/run
- Caller directory is preserved as `WFRUN_CALLER_DIR` for child scripts

## Notes

- `wfrun` does not depend on where the wrapper itself is located once invoked from `PATH`
- Root detection is based on finding `automation/` in current directory ancestry