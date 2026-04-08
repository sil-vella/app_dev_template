expen — Local Environment & Script Runner
🧠 Overview

expen is a global command-line tool that:

Loads environment variables from project-specific .env files
Lets you run project scripts interactively
Works with:
Bash (.sh)
Python (.py)
Ansible (.yml, .yaml)
Can be used from any directory
⚙️ Setup (one-time)
mkdir -p ~/bin
mv expen.sh ~/bin/expen
chmod +x ~/bin/expen

Add to ~/.zshrc:

export PATH="$HOME/bin:$PATH"

Then reload:

source ~/.zshrc
📁 Project Structure (recommended)
project/
│
├── .env.local
├── .env.prod
│
└── automation/
    ├── script1.sh
    ├── script2.py
    ├── deploy.yml
🚀 Usage
cd your-project
expen run local

or

expen run prod
🔐 What happens
Detects current directory
Loads:
.env.local (for local)
.env.prod (for prod)
Scans:
./automation/
Shows a numbered list of scripts
You select one
Script runs with environment variables loaded
🧪 Supported Scripts
Type	Execution
.sh	Bash
.py	Python
.yml, .yaml	Ansible
🔑 Key Behavior
Runs from any directory
Uses environment variables from the current project
Interactive script selection
Works in:
Terminal
Cursor
automation pipelines
⚠️ Notes
Must be run inside a project directory
Requires .env.local or .env.prod
Scripts must be inside automation/