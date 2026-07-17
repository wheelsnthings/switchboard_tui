#!/usr/bin/env python3
"""Local editable priority board server."""

from __future__ import annotations

import argparse
import datetime as dt
import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse


class PriorityBoardHandler(BaseHTTPRequestHandler):
    workspace: Path
    board_dir: Path

    def log_message(self, format: str, *args) -> None:
        print("%s - %s" % (self.address_string(), format % args))

    @property
    def priorities_path(self) -> Path:
        return self.workspace / "02_priorities" / "priorities.json"

    @property
    def removed_path(self) -> Path:
        return self.workspace / "02_priorities" / "removed.json"

    def read_json_array(self, path: Path) -> list:
        raw = path.read_text(encoding="utf-8") if path.exists() else "[]"
        data = json.loads(raw or "[]")
        if not isinstance(data, list):
            raise ValueError(f"{path.name} must contain an array")
        return data

    def write_json_array(self, path: Path, data: list) -> None:
        path.parent.mkdir(parents=True, exist_ok=True)
        temp_path = path.with_suffix(path.suffix + ".tmp")
        temp_path.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
        temp_path.replace(path)

    def send_bytes(self, status: int, body: bytes, content_type: str) -> None:
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def send_json(self, status: int, payload) -> None:
        self.send_bytes(status, json.dumps(payload, indent=2).encode("utf-8"), "application/json; charset=utf-8")

    def read_request_json(self):
        length = int(self.headers.get("Content-Length", "0"))
        body = self.rfile.read(length)
        return json.loads(body.decode("utf-8") or "{}")

    def do_GET(self) -> None:
        path = urlparse(self.path).path
        if path in {"/", "/index.html", "/04_system/priority-board/", "/04_system/priority-board/index.html"}:
            index_path = self.board_dir / "index.html"
            self.send_bytes(200, index_path.read_bytes(), "text/html; charset=utf-8")
            return
        if path == "/api/priorities":
            try:
                self.send_json(200, self.read_json_array(self.priorities_path))
            except Exception as exc:
                self.send_json(500, {"error": str(exc)})
            return
        if path == "/api/removed-priorities":
            try:
                self.send_json(200, self.read_json_array(self.removed_path))
            except Exception as exc:
                self.send_json(500, {"error": str(exc)})
            return
        self.send_json(404, {"error": "not found"})

    def do_POST(self) -> None:
        path = urlparse(self.path).path
        if path == "/api/priorities":
            try:
                data = self.read_request_json()
                if not isinstance(data, list):
                    raise ValueError("request body must be a JSON array")
                self.write_json_array(self.priorities_path, data)
                self.send_json(200, {"ok": True, "count": len(data)})
            except Exception as exc:
                self.send_json(400, {"error": str(exc)})
            return

        if path == "/api/remove-priority":
            try:
                payload = self.read_request_json()
                item_id = str(payload.get("id", "")).strip()
                item = payload.get("item")
                if not item_id:
                    raise ValueError("id is required")
                if not isinstance(item, dict):
                    raise ValueError("item is required")

                priorities = self.read_json_array(self.priorities_path)
                remaining = [entry for entry in priorities if str(entry.get("id", "")) != item_id]
                if len(remaining) == len(priorities):
                    raise ValueError(f"priority not found: {item_id}")

                removed = self.read_json_array(self.removed_path)
                archived_item = dict(item)
                archived_item["removedAt"] = dt.datetime.now().isoformat(timespec="seconds")
                archived_item["removedFrom"] = "priority_board"
                removed.append(archived_item)

                self.write_json_array(self.priorities_path, remaining)
                self.write_json_array(self.removed_path, removed)
                self.send_json(200, {"ok": True, "activeCount": len(remaining), "removedCount": len(removed)})
            except Exception as exc:
                self.send_json(400, {"error": str(exc)})
            return

        self.send_json(404, {"error": "not found"})


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--workspace", required=True, type=Path)
    parser.add_argument("--board-dir", required=True, type=Path)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", default=8765, type=int)
    args = parser.parse_args()

    handler = PriorityBoardHandler
    handler.workspace = args.workspace.resolve()
    handler.board_dir = args.board_dir.resolve()

    server = ThreadingHTTPServer((args.host, args.port), handler)
    print(f"Priority board: http://{args.host}:{args.port}/")
    print(f"Workspace: {handler.workspace}")
    print("Press Ctrl+C to stop.")
    server.serve_forever()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())