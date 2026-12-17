"""Browser/Claude Code bridge for the ECE Desktop Workbench dashboard.

Serves EE_Project_Dashboard.html over http://127.0.0.1:<port>/ and exposes the
same `Api` methods the PyWebView app uses (ee_desktop_app.Api) at
POST /api/<method> with a JSON array of positional arguments.

The dashboard detects it is not inside PyWebView and routes
`window.pywebview.api.*` calls here, so one HTML file works in:
  - the PyWebView desktop window (python ee_desktop_app.py)
  - Claude Code's browser pane / any local browser (python ee_dashboard_server.py)

Usage:  python ee_dashboard_server.py [--port 8765]
"""

import argparse
import json
import mimetypes
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(REPO_ROOT))

from ee_desktop_app import Api  # noqa: E402

DASHBOARD_HTML = REPO_ROOT / "EE_Project_Dashboard.html"
# Static files the dashboard embeds (e.g. the How It Flows sandbox iframe).
# Only these types, only inside Projects/ and 08_Interactive_Sandboxes/.
STATIC_ROOTS = [REPO_ROOT / "Projects", REPO_ROOT / "08_Interactive_Sandboxes"]
STATIC_EXTS = {".html", ".htm", ".css", ".js", ".svg", ".png", ".jpg", ".jpeg", ".gif", ".webp", ".json", ".woff", ".woff2"}

API = Api()
API_METHODS = {
    name for name in dir(Api)
    if not name.startswith("_") and callable(getattr(Api, name))
}


class DashboardHandler(BaseHTTPRequestHandler):
    server_version = "EEWorkbench/1.0"

    def _allowed_host(self) -> bool:
        # Block DNS-rebinding: only answer requests addressed to loopback.
        host = (self.headers.get("Host") or "").rsplit(":", 1)[0].strip("[]")
        return host in {"127.0.0.1", "localhost", "::1"}

    def _send(self, status: int, body: bytes, ctype: str) -> None:
        self.send_response(status)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def _json(self, status: int, payload) -> None:
        self._send(status, json.dumps(payload).encode("utf-8"), "application/json")

    def do_GET(self) -> None:
        if not self._allowed_host():
            return self._json(403, {"ok": False, "error": "Forbidden host"})
        if self.path.split("?", 1)[0] in ("/", "/dashboard", "/index.html"):
            return self._send(200, DASHBOARD_HTML.read_bytes(), "text/html; charset=utf-8")
        if self.path == "/health":
            return self._json(200, {"ok": True})
        static = self._static_file()
        if static is not None:
            ctype = mimetypes.guess_type(static.name)[0] or "application/octet-stream"
            if ctype.startswith("text/") or ctype in {"application/javascript", "application/json", "image/svg+xml"}:
                ctype += "; charset=utf-8"
            return self._send(200, static.read_bytes(), ctype)
        self._json(404, {"ok": False, "error": "Not found"})

    def _static_file(self):
        from urllib.parse import unquote, urlsplit
        rel = unquote(urlsplit(self.path).path).lstrip("/")
        if not rel:
            return None
        target = (REPO_ROOT / rel).resolve()
        if target.suffix.lower() not in STATIC_EXTS or not target.is_file():
            return None
        if not any(root.resolve() in target.parents for root in STATIC_ROOTS):
            return None
        return target

    def do_POST(self) -> None:
        if not self._allowed_host():
            return self._json(403, {"ok": False, "error": "Forbidden host"})
        # Cross-site pages cannot send application/json without a CORS
        # preflight, which this server never approves -> blocks CSRF.
        if "application/json" not in (self.headers.get("Content-Type") or ""):
            return self._json(415, {"ok": False, "error": "JSON required"})
        origin = self.headers.get("Origin")
        if origin and origin.split("://", 1)[-1].rsplit(":", 1)[0] not in {"127.0.0.1", "localhost", "[::1]"}:
            return self._json(403, {"ok": False, "error": "Forbidden origin"})

        if not self.path.startswith("/api/"):
            return self._json(404, {"ok": False, "error": "Not found"})
        method = self.path[len("/api/"):]
        if method not in API_METHODS:
            return self._json(404, {"ok": False, "error": f"Unknown API method: {method}"})

        try:
            length = int(self.headers.get("Content-Length") or 0)
            args = json.loads(self.rfile.read(length) or b"[]")
            if not isinstance(args, list):
                args = [args]
            result = getattr(API, method)(*args)
            self._json(200, result)
        except Exception as exc:  # surface errors to the dashboard, keep serving
            self._json(500, {"ok": False, "error": f"{type(exc).__name__}: {exc}"})

    def log_message(self, fmt, *args) -> None:
        sys.stderr.write("[ee-dashboard] " + (fmt % args) + "\n")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--port", type=int, default=8765)
    opts = parser.parse_args()
    httpd = ThreadingHTTPServer(("127.0.0.1", opts.port), DashboardHandler)
    print(f"ECE Workbench dashboard: http://127.0.0.1:{opts.port}/dashboard", flush=True)
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
