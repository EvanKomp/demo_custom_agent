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
| `examples/literature/excerpts.json` | Verbatim excerpts from open-access papers, with citations and licenses |
| `sandbox/`, `scripts/sandbox.sh` | The clean Claude Code sandbox for notebook 00, you can kind of igore this|
| `results/` | Tables written by notebook 01 |
| `workspace/` | The only folder the notebook 01 agent's file tools can touch (recreated by the notebook) |

