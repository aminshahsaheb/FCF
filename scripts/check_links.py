#!/usr/bin/env python3
"""Check that relative links in Markdown files point to files that exist and,
for in-file anchors, that a matching heading exists. External links are not fetched."""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LINK = re.compile(r"(?<!\!)\[[^\]]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)|\!\[[^\]]*\]\(([^)\s]+)\)|<img[^>]+src=\"([^\"]+)\"")
SKIP_DIRS = {".git", "node_modules"}


def slug(heading: str) -> str:
    s = heading.strip().lower()
    s = re.sub(r"[^\w\- ]", "", s, flags=re.UNICODE)
    return re.sub(r"\s", "-", s)


def anchors(path: Path) -> set:
    out, fence = set(), False
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.startswith("```"):
            fence = not fence
        if not fence and line.startswith("#"):
            out.add(slug(line.lstrip("#")))
    return out


def main() -> int:
    bad = 0
    for md in sorted(ROOT.rglob("*.md")):
        if SKIP_DIRS & set(md.relative_to(ROOT).parts) or "baseline" in md.parts and md.name.endswith(".fa.md"):
            continue
        text = md.read_text(encoding="utf-8")
        text = re.sub(r"```.*?```", "", text, flags=re.S)
        for m in LINK.finditer(text):
            target = next(g for g in m.groups() if g)
            if re.match(r"^(https?:|mailto:|#$)", target):
                continue
            path_part, _, frag = target.partition("#")
            dest = md if not path_part else (md.parent / path_part).resolve()
            if not dest.exists():
                print(f"BROKEN  {md.relative_to(ROOT)} -> {target}")
                bad += 1
            elif frag and dest.suffix == ".md" and slug(frag) not in anchors(dest):
                print(f"ANCHOR  {md.relative_to(ROOT)} -> {target}")
                bad += 1
    print("link check:", "FAILED" if bad else "ok", f"({bad} problem(s))")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
