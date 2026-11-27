#!/usr/bin/env python3
"""Rebuild the index table of each docs README from the files' status and title."""

import re
import sys
from pathlib import Path

DOCS = Path(__file__).resolve().parents[2] / "docs"
INDEXES = {
    "01-requirements": ["*.md"],
    "02-decisions": ["*.md"],
    "03-planning": ["features/*.md"],
}
SKIP = {"README.md", "TEMPLATE.md"}
BLOCK = re.compile(r"(<!-- index:start -->\n).*?(<!-- index:end -->)", re.S)


def row(folder: Path, path: Path) -> str:
    text = path.read_text(encoding="utf-8")
    status = re.search(r"\A---\n.*?^status:\s*(\S+)", text, re.S | re.M)
    title = re.search(r"^# (.+)$", text, re.M)
    if not status or not title:
        sys.exit(f"{path}: needs frontmatter 'status:' and a '# ' title")
    link = path.relative_to(folder).as_posix()
    return f"| [{title.group(1)}]({link}) | `{status.group(1)}` |\n"


def main() -> None:
    check = "--check" in sys.argv
    stale = []
    for name, patterns in INDEXES.items():
        folder = DOCS / name
        files = sorted(
            p for pattern in patterns for p in folder.glob(pattern) if p.name not in SKIP
        )
        table = "| Document | Status |\n|---|---|\n" + "".join(row(folder, p) for p in files)
        readme = folder / "README.md"
        text = readme.read_text(encoding="utf-8")
        if not BLOCK.search(text):
            sys.exit(f"{readme}: index markers are missing")
        updated = BLOCK.sub(lambda m: m.group(1) + table + m.group(2), text)
        if updated != text:
            stale.append(readme)
            if not check:
                readme.write_text(updated, encoding="utf-8")
    if check and stale:
        sys.exit("Out of date, run 'make sync-docs-status': " + ", ".join(map(str, stale)))


if __name__ == "__main__":
    main()
