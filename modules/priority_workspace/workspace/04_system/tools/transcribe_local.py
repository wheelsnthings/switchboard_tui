#!/usr/bin/env python3
"""Local Faster-Whisper transcription helper for Priority Workspace.

This uses the same approach as the standalone local-whisper project, adapted for
Priority Workspace meeting folders. It scans 01_meetings for raw audio/video and
writes transcript.md/txt/json/srt/vtt under each meeting's transcripts folder.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from faster_whisper import WhisperModel

AUDIO_EXTENSIONS = {
    ".m4a",
    ".mp3",
    ".wav",
    ".mp4",
    ".aac",
    ".flac",
    ".ogg",
    ".wma",
    ".webm",
    ".mov",
    ".mkv",
}


def format_timestamp(seconds: float, separator: str = ".") -> str:
    milliseconds = int(round(seconds * 1000))
    hours, remainder = divmod(milliseconds, 3_600_000)
    minutes, remainder = divmod(remainder, 60_000)
    secs, millis = divmod(remainder, 1000)
    return f"{hours:02}:{minutes:02}:{secs:02}{separator}{millis:03}"


def write_markdown(path: Path, source: Path, info, segments: list[dict]) -> None:
    lines = [
        f"# Transcript: {source.name}",
        "",
        f"- Source: `{source}`",
        f"- Detected language: `{info.language}`",
        f"- Language probability: `{info.language_probability:.2f}`",
        f"- Duration: `{format_timestamp(info.duration)}`",
        "",
        "## Transcript",
        "",
    ]

    for segment in segments:
        start = format_timestamp(segment["start"])
        end = format_timestamp(segment["end"])
        lines.append(f"### {start} - {end}")
        lines.append("")
        lines.append(segment["text"].strip())
        lines.append("")

    path.write_text("\n".join(lines), encoding="utf-8")


def write_text(path: Path, segments: list[dict]) -> None:
    text = "\n".join(segment["text"].strip() for segment in segments)
    path.write_text(text + "\n", encoding="utf-8")


def write_json(path: Path, source: Path, info, segments: list[dict]) -> None:
    payload = {
        "source": str(source),
        "language": info.language,
        "language_probability": info.language_probability,
        "duration": info.duration,
        "segments": segments,
    }
    path.write_text(json.dumps(payload, indent=2), encoding="utf-8")


def write_srt(path: Path, segments: list[dict]) -> None:
    blocks = []
    for index, segment in enumerate(segments, start=1):
        start = format_timestamp(segment["start"], separator=",")
        end = format_timestamp(segment["end"], separator=",")
        blocks.append(f"{index}\n{start} --> {end}\n{segment['text'].strip()}")
    path.write_text("\n\n".join(blocks) + "\n", encoding="utf-8")


def write_vtt(path: Path, segments: list[dict]) -> None:
    blocks = ["WEBVTT", ""]
    for segment in segments:
        start = format_timestamp(segment["start"])
        end = format_timestamp(segment["end"])
        blocks.append(f"{start} --> {end}")
        blocks.append(segment["text"].strip())
        blocks.append("")
    path.write_text("\n".join(blocks), encoding="utf-8")


def find_media_files(workspace: Path) -> list[Path]:
    meetings_root = workspace / "01_meetings"
    if not meetings_root.exists():
        return []

    files = [
        path
        for path in meetings_root.rglob("*")
        if path.is_file() and path.suffix.lower() in AUDIO_EXTENSIONS and "transcripts" not in path.parts
    ]
    return sorted(files, key=lambda path: (path.suffix.lower() != ".m4a", str(path).lower()))


def meeting_root_for(media_path: Path) -> Path | None:
    parents = list(media_path.parents)
    for parent in parents:
        if parent.parent.name == "01_meetings":
            return parent
    return None


def output_dir_for(media_path: Path) -> Path:
    meeting_root = meeting_root_for(media_path)
    if meeting_root is None:
        output_root = media_path.parent / "transcripts" / media_path.stem
    else:
        output_root = meeting_root / "transcripts" / media_path.stem
    output_root.mkdir(parents=True, exist_ok=True)
    return output_root


def transcript_exists(output_dir: Path) -> bool:
    return (output_dir / "transcript.md").exists()


def transcribe_file(model: WhisperModel, audio_path: Path, output_dir: Path, overwrite: bool) -> bool:
    if transcript_exists(output_dir) and not overwrite:
        print(f"Skipping existing transcript: {output_dir}")
        return False

    print(f"Transcribing: {audio_path}")
    segment_iter, info = model.transcribe(
        str(audio_path),
        beam_size=5,
        vad_filter=True,
    )
    segments = [
        {
            "id": segment.id,
            "start": segment.start,
            "end": segment.end,
            "text": segment.text,
        }
        for segment in segment_iter
    ]

    write_markdown(output_dir / "transcript.md", audio_path, info, segments)
    write_text(output_dir / "transcript.txt", segments)
    write_json(output_dir / "transcript.json", audio_path, info, segments)
    write_srt(output_dir / "transcript.srt", segments)
    write_vtt(output_dir / "transcript.vtt", segments)

    print(f"Wrote: {output_dir}")
    return True


def main() -> int:
    parser = argparse.ArgumentParser(description="Transcribe Priority Workspace meeting audio/video files.")
    parser.add_argument("--workspace", type=Path, default=Path("."))
    parser.add_argument("--model", default="small")
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--compute-type", default="int8")
    parser.add_argument("--overwrite", action="store_true")
    args = parser.parse_args()

    workspace = args.workspace.resolve()
    files = find_media_files(workspace)
    if not files:
        print(f"No audio/video files found under: {workspace / '01_meetings'}")
        print("Use Process Inbox first so .m4a files are moved into a meeting folder.")
        return 0

    print(f"Loading model: {args.model} ({args.device}, {args.compute_type})")
    model = WhisperModel(args.model, device=args.device, compute_type=args.compute_type)

    completed = 0
    for audio_path in files:
        if transcribe_file(model, audio_path, output_dir_for(audio_path), args.overwrite):
            completed += 1

    print(f"Done. Created {completed} transcript set(s).")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except ModuleNotFoundError as exc:
        print(f"ERROR: Missing Python package: {exc.name}", file=sys.stderr)
        print("Install faster-whisper, or point the module at a venv that already has it.", file=sys.stderr)
        raise SystemExit(1)