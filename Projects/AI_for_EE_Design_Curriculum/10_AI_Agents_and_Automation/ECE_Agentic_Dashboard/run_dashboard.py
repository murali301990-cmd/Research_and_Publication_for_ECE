"""One-click launcher for ECE Agentic AI Dashboard (FastAPI + Uvicorn)."""

import sys
import threading
import webbrowser
from pathlib import Path

import uvicorn

ROOT_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT_DIR))

from backend.workspace_guard import ensure_workspace_structure


def open_browser_later():
    webbrowser.open("http://127.0.0.1:8080")


if __name__ == "__main__":
    workspace_dir = ROOT_DIR.parents[2] if len(ROOT_DIR.parents) >= 3 else ROOT_DIR
    ensure_workspace_structure(workspace_dir)
    threading.Timer(1.2, open_browser_later).start()
    uvicorn.run("backend.main:app", host="127.0.0.1", port=8080, reload=False)
