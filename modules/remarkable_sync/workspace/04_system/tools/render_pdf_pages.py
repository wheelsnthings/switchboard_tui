import argparse
from pathlib import Path

import fitz


def render_pdf(pdf_path: Path, output_dir: Path, dpi: int) -> int:
    output_dir.mkdir(parents=True, exist_ok=True)
    doc = fitz.open(pdf_path)
    scale = dpi / 72.0
    matrix = fitz.Matrix(scale, scale)
    for index, page in enumerate(doc, start=1):
        pixmap = page.get_pixmap(matrix=matrix, alpha=False)
        output_path = output_dir / f"page-{index:03d}.png"
        pixmap.save(output_path)
    return len(doc)


def main() -> int:
    parser = argparse.ArgumentParser(description="Render PDF pages to PNG files.")
    parser.add_argument("pdf", type=Path)
    parser.add_argument("output_dir", type=Path)
    parser.add_argument("--dpi", type=int, default=180)
    args = parser.parse_args()
    count = render_pdf(args.pdf, args.output_dir, args.dpi)
    print(count)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())