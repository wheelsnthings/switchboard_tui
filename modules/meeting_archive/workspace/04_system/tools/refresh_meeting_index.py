#!/usr/bin/env python3
"""Build the Meeting Archive searchable index from meeting folders."""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8") if path.exists() else ""


def first_heading(text: str, fallback: str) -> str:
    for line in text.splitlines():
        if line.startswith("# "):
            return line[2:].strip()
    return fallback


def clean_line(line: str) -> str:
    line = line.strip()
    line = re.sub(r"^[-*]\s+", "", line)
    line = line.replace("`", "")
    return line.strip()


def section_text(markdown: str, section_name: str) -> str:
    wanted = section_name.strip().lower()
    lines = markdown.splitlines()
    collecting = False
    collected: list[str] = []
    for line in lines:
        stripped = line.strip()
        if stripped.startswith("## "):
            title = stripped[3:].strip().lower()
            if collecting:
                break
            collecting = title == wanted
            continue
        if collecting:
            clean = clean_line(stripped)
            if clean:
                collected.append(clean)
    return "\n".join(collected).strip()


def display_summary(summary_text: str) -> str:
    for section in ("Searchable Narrative", "Summary", "Context", "Major Topics"):
        value = section_text(summary_text, section)
        if value:
            return value

    lines = []
    skip_sections = {"source materials"}
    current_section = ""
    for line in summary_text.splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            if stripped.startswith("## "):
                current_section = stripped[3:].strip().lower()
            continue
        if current_section in skip_sections:
            continue
        clean = clean_line(stripped)
        if clean.lower().startswith("date:"):
            continue
        if clean:
            lines.append(clean)
    return "\n".join(lines).strip()


def full_summary(summary_text: str) -> str:
    lines = []
    for line in summary_text.splitlines():
        clean = clean_line(line)
        if clean:
            lines.append(clean)
    return "\n".join(lines).strip()


def meeting_date_from_name(name: str) -> str:
    match = re.match(r"^(\d{4}-\d{2}-\d{2})__", name)
    return match.group(1) if match else ""


def list_source_files(workspace: Path, meeting_dir: Path) -> list[str]:
    files = []
    for path in sorted(meeting_dir.rglob("*")):
        if path.is_file() and path.name != ".gitkeep":
            files.append(str(path.relative_to(workspace)).replace("\\", "/"))
    return files


def build_index(workspace: Path) -> list[dict]:
    meetings_root = workspace / "01_meetings"
    entries = []
    if not meetings_root.exists():
        return entries

    for meeting_dir in sorted([p for p in meetings_root.iterdir() if p.is_dir()], reverse=True):
        summary_path = meeting_dir / "summary.md"
        actions_path = meeting_dir / "actions.md"
        transcript_texts = [read_text(path) for path in sorted(meeting_dir.glob("transcripts/*/transcript.txt"))]
        summary_text = read_text(summary_path)
        actions_text = read_text(actions_path)
        searchable = "\n".join([summary_text, actions_text, *transcript_texts])
        title = first_heading(summary_text, meeting_dir.name)
        if title.lower().startswith("summary -"):
            title = title.split("-", 1)[1].strip()
        if title.lower().startswith("meeting summary -"):
            title = title.split("-", 1)[1].strip()

        entries.append({
            "id": meeting_dir.name,
            "date": meeting_date_from_name(meeting_dir.name),
            "title": title or meeting_dir.name,
            "path": str(meeting_dir.relative_to(workspace)).replace("\\", "/"),
            "summaryPath": str(summary_path.relative_to(workspace)).replace("\\", "/") if summary_path.exists() else "",
            "summary": display_summary(summary_text),
            "fullSummary": full_summary(summary_text),
            "sourceFiles": list_source_files(workspace, meeting_dir),
            "hasSummary": summary_path.exists(),
            "hasTranscript": any(transcript_texts),
            "searchText": searchable.lower(),
        })
    return entries


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--workspace", type=Path, default=Path("."))
    args = parser.parse_args()
    workspace = args.workspace.resolve()
    index = build_index(workspace)
    index_path = workspace / "02_index" / "meetings.json"
    index_path.parent.mkdir(parents=True, exist_ok=True)
    index_path.write_text(json.dumps(index, indent=2) + "\n", encoding="utf-8")
    print(f"Indexed {len(index)} meeting(s): {index_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())