#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Install, register and smoke-test the llm-sandbox-builder MCP server (Windows first, works anywhere).

Steps
  3. pip install -r requirements.txt (with this same Python) and check "import mcp".
  4. Merge "llm-sandbox-builder" into the MCP config without touching other servers:
       Claude Desktop: %APPDATA%\\Claude\\claude_desktop_config.json
                       (also the Microsoft Store copy under %LOCALAPPDATA%\\Packages\\Claude_*\\...\\Roaming\\Claude\\ if present)
       Claude Code:    <workspace>\\.mcp.json   (project scope)
     Every file is backed up next to itself before it is changed.
  5. Start the server over stdio as a real MCP client would, call
     recommend_modules("4GB VRAM local RAG", "hybrid search and INT4 quantization", 3, 4.0),
     and print the paths plus a restart reminder.

Usage (from the folder that holds 08_Interactive_Sandboxes):
  python 08_Interactive_Sandboxes\\mcp_sandbox_builder\\install.py            # Desktop + .mcp.json in the current folder
  python ...\\install.py --target desktop                                       # only Claude Desktop
  python ...\\install.py --target code --workspace C:\\Users\\mural\\Claude      # only Claude Code
  python ...\\install.py --dry-run                                             # show what would change, write nothing
  python ...\\install.py --command python                                      # write "python" instead of this interpreter's full path
"""
from __future__ import annotations

import argparse
import asyncio
import datetime as dt
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

NAME = "llm-sandbox-builder"
HERE = Path(__file__).resolve().parent
SERVER = HERE / "server.py"
REQS = HERE / "requirements.txt"

for _s in (sys.stdout, sys.stderr):
    try:
        _s.reconfigure(errors="replace")
    except (AttributeError, ValueError):
        pass


def step(msg: str) -> None:
    print(f"\n== {msg}", flush=True)


def fail(msg: str) -> None:
    print(f"\nERROR: {msg}", file=sys.stderr, flush=True)
    sys.exit(1)


# --- step 3 ---------------------------------------------------------------
def pip_install(dry: bool) -> None:
    step(f"Step 3: pip install -r {REQS}")
    cmd = [sys.executable, "-m", "pip", "install", "-r", str(REQS)]
    print("   " + " ".join(f'"{c}"' if " " in c else c for c in cmd))
    if not dry:
        r = subprocess.run(cmd)
        if r.returncode:
            fail("pip install failed (see above). Nothing was registered.")
    r = subprocess.run([sys.executable, "-c", "import mcp; print('MCP OK')"], capture_output=True, text=True)
    lines = (r.stdout or r.stderr or "").strip().splitlines()
    print("   " + (lines[-1] if lines else "(no output)"))
    if r.returncode and not dry:
        fail("'import mcp' failed after install.")


# --- step 4 ---------------------------------------------------------------
def desktop_configs() -> list[Path]:
    found = []
    appdata = os.environ.get("APPDATA")
    if appdata:
        found.append(Path(appdata) / "Claude" / "claude_desktop_config.json")
    local = os.environ.get("LOCALAPPDATA")
    if local:  # Microsoft Store (MSIX) build keeps its own copy
        for pkg in sorted((Path(local) / "Packages").glob("Claude_*")):
            p = pkg / "LocalCache" / "Roaming" / "Claude" / "claude_desktop_config.json"
            if p.exists() or p.parent.exists():
                found.append(p)
    if not appdata and sys.platform == "darwin":
        found.append(Path.home() / "Library" / "Application Support" / "Claude" / "claude_desktop_config.json")
    elif not appdata:
        found.append(Path.home() / ".config" / "Claude" / "claude_desktop_config.json")
    return found


def merge(path: Path, entry: dict, dry: bool) -> str:
    data = {}
    if path.exists():
        raw = path.read_text(encoding="utf-8-sig")
        if raw.strip():
            try:
                data = json.loads(raw)
            except ValueError as e:
                fail(f"{path} is not valid JSON ({e}). Fix or move it, then run again. Nothing was changed.")
        if not isinstance(data, dict):
            fail(f"{path} does not hold a JSON object. Nothing was changed.")
    servers = data.get("mcpServers")
    if servers is None:
        servers = data["mcpServers"] = {}
    if not isinstance(servers, dict):
        fail(f'"mcpServers" in {path} is not an object. Nothing was changed.')
    old = servers.get(NAME)
    if old == entry:
        return "already up to date"
    action = "updated" if old else "added"
    others = [k for k in servers if k != NAME]
    servers[NAME] = entry
    if dry:
        return f"would be {action} (keeps {len(others)} other servers: {', '.join(others) or 'none'})"
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.exists():
        bak = path.with_name(path.name + "." + dt.datetime.now().strftime("%Y%m%d-%H%M%S") + ".bak")
        shutil.copy2(path, bak)
        print(f"   backup: {bak}")
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    json.loads(tmp.read_text(encoding="utf-8"))  # re-read before replacing
    os.replace(tmp, path)
    return f"{action} (kept {len(others)} other servers: {', '.join(others) or 'none'})"


def register(target: str, workspace: Path, command: str, dry: bool) -> list[Path]:
    step("Step 4: register in the MCP config")
    entry = {"command": command, "args": [str(SERVER)]}
    print(f'   entry: "{NAME}": {json.dumps(entry)}')
    done = []
    if target in ("auto", "desktop"):
        cfgs = desktop_configs()
        existing = [p for p in cfgs if p.exists() or p.parent.exists()]
        for p in existing or cfgs[:1]:
            print(f"   Claude Desktop: {p} -> {merge(p, entry, dry)}")
            done.append(p)
    if target in ("auto", "code"):
        p = workspace / ".mcp.json"
        print(f"   Claude Code:    {p} -> {merge(p, entry, dry)}")
        done.append(p)
    return done


# --- step 5 ---------------------------------------------------------------
async def _call_over_stdio(command: str) -> dict:
    from mcp.client.session import ClientSession
    from mcp.client.stdio import StdioServerParameters, stdio_client
    params = StdioServerParameters(command=command, args=[str(SERVER)])
    async with stdio_client(params) as streams:
        read, write = streams[0], streams[1]
        async with ClientSession(read, write) as session:
            await session.initialize()
            tools = sorted(t.name for t in (await session.list_tools()).tools)
            res = await session.call_tool("recommend_modules", {
                "idea": "4GB VRAM local RAG", "task": "hybrid search and INT4 quantization",
                "max_modules": 3, "vram_gb": 4.0})
            text = "".join(getattr(c, "text", "") for c in res.content)
            return {"tools": tools, "is_error": bool(getattr(res, "is_error", getattr(res, "isError", False))), "text": text}


def smoke(command: str) -> None:
    step("Step 5: smoke test over MCP stdio")
    try:
        out = asyncio.run(asyncio.wait_for(_call_over_stdio(command), timeout=90))
    except Exception as e:  # noqa: BLE001 - report any client failure plainly
        fail(f"MCP smoke test failed: {type(e).__name__}: {e}")
    print(f"   tools: {', '.join(out['tools'])}")
    if out["is_error"]:
        fail("recommend_modules returned an error: " + out["text"][:500])
    data = json.loads(out["text"])
    print('   recommend_modules("4GB VRAM local RAG", "hybrid search and INT4 quantization", 3, 4.0):')
    for r in data["recommendations"]:
        print(f"     {r['rank']}. M{r['id']:02d} {r['title']}  (score {r['score']})")
    print("   " + data["hardware_note"])


def main() -> None:
    ap = argparse.ArgumentParser(description="Install and register the llm-sandbox-builder MCP server.")
    ap.add_argument("--target", choices=["auto", "desktop", "code"], default="auto",
                    help="auto = Claude Desktop config and .mcp.json in --workspace (default)")
    ap.add_argument("--workspace", type=Path, default=Path.cwd(), help="folder whose .mcp.json Claude Code reads (default: current folder)")
    ap.add_argument("--command", default=os.path.abspath(sys.executable),
                    help='interpreter written to the config (default: this Python\'s full path; use "python" for the bare name)')
    ap.add_argument("--dry-run", action="store_true", help="show what would change and write nothing")
    ap.add_argument("--skip-pip", action="store_true", help="skip step 3")
    a = ap.parse_args()
    if sys.version_info < (3, 10):
        fail(f"Python 3.10 or newer is needed, this is {sys.version.split()[0]}.")
    if not SERVER.exists():
        fail(f"server.py not found next to install.py ({SERVER}).")
    if not a.skip_pip:
        pip_install(a.dry_run)
    cfgs = register(a.target, a.workspace.resolve(), a.command, a.dry_run)
    if not a.dry_run:
        smoke(a.command)
    step("Done" if not a.dry_run else "Dry run finished, nothing was written")
    print(f"   server.py:   {SERVER}")
    for p in cfgs:
        print(f"   MCP config:  {p}")
    print(f"   sandboxes:   {SERVER.parent.parent}  (index.html is written on the first build)")
    print("\n   Restart Claude Desktop fully (quit from the tray icon, then reopen), or run /mcp in Claude Code")
    print("   to reload MCP servers. Then ask: 'build sandboxes for a 4GB VRAM local RAG project'.")


if __name__ == "__main__":
    main()
