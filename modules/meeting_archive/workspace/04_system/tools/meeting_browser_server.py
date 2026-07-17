#!/usr/bin/env python3
"""Local Meeting Archive browser/search server."""

from __future__ import annotations

import argparse
import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse


class MeetingBrowserHandler(BaseHTTPRequestHandler):
    workspace: Path
    browser_dir: Path

    @property
    def index_path(self) -> Path:
        return self.workspace / "02_index" / "meetings.json"

    def log_message(self, format: str, *args) -> None:
        print("%s - %s" % (self.address_string(), format % args))

    def send_bytes(self, status: int, body: bytes, content_type: str) -> None:
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def send_json(self, status: int, payload) -> None:
        self.send_bytes(status, json.dumps(payload, indent=2).encode("utf-8"), "application/json; charset=utf-8")

    def do_GET(self) -> None:
        path = urlparse(self.path).path
        if path in {"/", "/index.html"}:
            self.send_bytes(200, (self.browser_dir / "index.html").read_bytes(), "text/html; charset=utf-8")
            return
        if path == "/api/meetings":
            try:
                raw = self.index_path.read_text(encoding="utf-8") if self.index_path.exists() else "[]"
                data = json.loads(raw or "[]")
                if not isinstance(data, list):
                    raise ValueError("meetings.json must contain an array")
                self.send_json(200, data)
            except Exception as exc:
                self.send_json(500, {"error": str(exc)})
            return
        self.send_json(404, {"error": "not found"})


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--workspace", required=True, type=Path)
    parser.add_argument("--browser-dir", required=True, type=Path)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", default=8775, type=int)
    args = parser.parse_args()
    handler = MeetingBrowserHandler
    handler.workspace = args.workspace.resolve()
    handler.browser_dir = args.browser_dir.resolve()
    server = ThreadingHTTPServer((args.host, args.port), handler)
    print(f"Meeting browser: http://{args.host}:{args.port}/")
    print(f"Workspace: {handler.workspace}")
    print("Press Ctrl+C to stop.")
    server.serve_forever()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())