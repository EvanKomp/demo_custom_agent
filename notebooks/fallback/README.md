# Fallback tool

`new_tool.py` holds one tool Copilot generated during rehearsal, saved unchanged. Notebook 01's "If it breaks" cell runs it to define `NEW_TOOL` and `NEW_TOOL_EXAMPLE`.

To save it: copy the whole generated cell into `new_tool.py`. Add the imports it needs at the top (`json`, `from langchain_core.tools import tool`) so the file also runs on its own.
