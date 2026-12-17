# llm-sandbox-builder (MCP server)

Recommends and builds interactive HTML sandboxes for 20 LLM and AI-systems modules
(Stage I core mechanics to Stage V production and safety). Every page has range sliders,
a live SVG plot, the equations, an ECE / signal-processing analogy and a units table.
Pages are self-contained and open offline.

Tools: `list_modules()`, `recommend_modules(idea, task, max_modules=6, vram_gb=4.0)`,
`build_sandboxes(project_slug, idea, task, rev="RevA", max_modules=5, vram_gb=4.0)`.

Output: `08_Interactive_Sandboxes\index.html` (all builds) and
`08_Interactive_Sandboxes\<slug>_<rev>\` (one project). Set `LLM_SANDBOX_OUTPUT_DIR` to write elsewhere.

Works with mcp 1.x (FastMCP) and mcp 2.x (MCPServer). Needs Python 3.10 or newer.

## Install on Windows (Command Prompt)

Put this folder at `C:\Users\mural\Claude\08_Interactive_Sandboxes\mcp_sandbox_builder`, then:

```bat
cd C:\Users\mural\Claude
python 08_Interactive_Sandboxes\mcp_sandbox_builder\install.py --dry-run
python 08_Interactive_Sandboxes\mcp_sandbox_builder\install.py
```

The dry run shows what would change and writes nothing. The real run does:
1. `pip install -r requirements.txt` with the same Python, then `import mcp` check.
2. Merges `"llm-sandbox-builder"` into `%APPDATA%\Claude\claude_desktop_config.json`
   (and the Microsoft Store copy if present) and into `.mcp.json` in the current folder.
   Other servers are kept, and each file is backed up as `*.YYYYMMDD-HHMMSS.bak` first.
   It stops without writing if a config file is not valid JSON.
3. Starts the server over stdio and calls
   `recommend_modules("4GB VRAM local RAG", "hybrid search and INT4 quantization", 3, 4.0)`.

Options: `--target desktop` or `--target code`, `--workspace <folder>`,
`--command python` (writes the bare name instead of the full interpreter path), `--skip-pip`.

If `python` opens the Microsoft Store, use `py -3` in its place.

Then quit Claude Desktop from the tray icon and reopen it, or run `/mcp` in Claude Code.

## Manual install instead

```bat
python -m pip install -r 08_Interactive_Sandboxes\mcp_sandbox_builder\requirements.txt
python -c "import mcp; print('MCP OK')"
```

Add this inside `"mcpServers"` in the config file (use your own path and double the backslashes):

```json
"llm-sandbox-builder": {
  "command": "python",
  "args": ["C:\\Users\\mural\\Claude\\08_Interactive_Sandboxes\\mcp_sandbox_builder\\server.py"]
}
```

## Try it without an MCP client

```bat
python server.py --recommend "4GB VRAM local RAG" "hybrid search and INT4 quantization" 3 4.0
python server.py --build demo "4GB VRAM local RAG" "hybrid search and INT4 quantization"
```
