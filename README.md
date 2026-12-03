# Custom agent loops with LangGraph

Here we cover: 
- what a ReAct agent is (the foundation that is built off of for most agents) 
- tools like Claude Code runs one
- how to build the same loop yourself in LangGraph
- and add tools to it (even if you dont know how to code), 
- measure what it costs to run these agents
- when to use a pipeline instead instead of a react loop


## Goals
1. more transparency into what is happening in the harness wrapped around the LLM that turns it into an agent.
2. understanding how to cost the execution of agents
3. learning the basics of how and when to build a custom agent

> If you can read python, follow along with the code, if you can't listen to my words! close your eyes if you need to. As context, I did not write one like of python producing this tutorial, I asked for specific things and CoPilot will deliver them for you to test and give feedback on!

## Notebooks

1. `notebooks/00_claude_code.ipynb`: the ReAct loop and its parts (harness, tools, model, tokens; state, nodes, edges). Then Claude Code in a clean sandbox, writes itself a PubChem skill from a plain-language tool request and uses it. macOS or Linux.
2. `notebooks/01_loop.ipynb`: the loop built by hand in LangGraph, step by step, curated tools, and one tool generation demo from a plain-language request. Token cost with energy and CO2 estimates, and finally pipeline that reads excerpts from papers and compares the growth they report with flux balance analysis using tool calls.

## Quickstart

### All in VS Code (no terminal)

Run each "Setup" task from the Command Palette (Cmd/Ctrl+Shift+P → **Tasks: Run Task**). A panel shows each task's output; you don't type anything in it.

0. Install Miniconda with its graphical installer (the `.pkg` on macOS, the `.exe` on Windows), then restart VS Code. On Windows, tick **Add Miniconda3 to my PATH** in the installer, or the tasks can't find `conda`.
1. **Clone:** Command Palette → **Git: Clone**, paste the repo URL, pick a folder, click **Open**. (On a Mac without git, VS Code offers to install it.)
2. Run task **1. Setup: create or update the conda env** (a few minutes; safe to re-run).
3. Run task **2. Setup: create .env from .env.example**, then open `.env` in the Explorer and fill in the proxy URL, your LiteLLM key, and a model name. Get a key for your charge code at https://dev-ai.nlr.gov/
4. Run task **3. Setup: list models my key can use**, then task **4. Setup: test one model call**.
5. Open a notebook in `notebooks/`, click **Select Kernel**, and choose `agent-seminar`.

### From a terminal

1. Install Miniforge or Miniconda, then create the environment (about 2 minutes):
   ```
   conda env create -f environment.yml
   ```
2. Get a LiteLLM key for your charge code. Copy `.env.example` to `.env` and fill in the proxy URL, the key, and a model name. Go to https://dev-ai.nlr.gov/ Check it:
   ```
   conda activate agent-seminar
   python scripts/test_key.py --list
   python scripts/test_key.py
   ```
3. Open the notebooks from the `notebooks/` folder in VS Code or Jupyter and select the `agent-seminar` kernel.

To follow notebook 00 you also need Claude Code and a Claude account. To follow notebook 01 section 5 you need VS Code with GitHub Copilot.

## Layout

| Path | What it is |
|---|---|
| `.vscode/tasks.json` | The no-terminal setup tasks (Tasks: Run Task) |
| `examples/literature/excerpts.json` | Verbatim excerpts from open-access papers, with citations and licenses |
| `sandbox/`, `scripts/sandbox.sh` | The clean Claude Code sandbox for notebook 00, you can kind of igore this|
| `results/` | Tables written by notebook 01 |
| `workspace/` | The only folder the notebook 01 agent's file tools can touch (recreated by the notebook) |

