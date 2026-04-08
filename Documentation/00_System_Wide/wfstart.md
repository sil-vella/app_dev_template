wfstart — Workflow Starter Command
🧠 Overview

wfstart is a global command that запускаes your workflow script:

/Users/sil/Documents/Work/00Utilities/scripts/00_workflow/wf_start_new.py

It allows you to run your workflow from any directory without needing to manually navigate to the script location.

🚀 Usage
wfstart

Optional arguments can be passed through:

wfstart arg1 arg2
🔐 Behavior
Executes the Python workflow script using python3
Runs from any location in the terminal
Does not depend on the current working directory
Passes any provided arguments to the script