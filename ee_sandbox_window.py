"""Open one interactive sandbox (.html) in its own native desktop window (PyWebView).

Launched by ee_desktop_app.Api.open_file for .html files, so sandboxes open as
standalone app windows instead of browser tabs. Each sandbox runs in its own
process, so several can be open at once and closing one never affects the
workbench.

Usage:  pythonw ee_sandbox_window.py <path-to-sandbox.html>
"""

import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit("Usage: ee_sandbox_window.py <sandbox.html>")
    target = Path(sys.argv[1]).resolve()
    if target.suffix.lower() not in {".html", ".htm"} or not target.is_file():
        raise SystemExit(f"Not a sandbox HTML file: {target}")
    if REPO_ROOT not in target.parents:
        raise SystemExit(f"Sandbox must be inside the workspace: {target}")

    import webview

    title = target.stem.replace("_", " ")
    webview.create_window(
        f"{title} — ECE Sandbox",
        target.as_uri(),
        width=1280,
        height=820,
        min_size=(640, 480),
    )
    webview.start()


if __name__ == "__main__":
    main()
