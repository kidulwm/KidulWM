#!/usr/bin/env python3
"""zombie-cut — remove a named Zig declaration (with its doc comment) from a file.

Brace-aware, so a function body with strings and nested blocks goes cleanly. Dry-run
by default: prints the line range it would remove. Pass --apply to write.

Usage: zombie-cut.py FILE NAME [NAME ...] [--apply]
"""
import re
import sys

DECL = re.compile(r"^(\s*)(pub\s+)?(fn|const|var)\s+([A-Za-z_][A-Za-z0-9_]*)[\s(=]")


def find_range(lines, name):
    for i, line in enumerate(lines):
        m = DECL.match(line)
        if not m or m.group(4) != name:
            continue
        start = i
        while start > 0 and lines[start - 1].lstrip().startswith("///"):
            start -= 1
        # walk to the matching close of the declaration's brace block
        depth = 0
        seen_open = False
        for j in range(i, len(lines)):
            for ch in lines[j]:
                if ch == "{":
                    depth += 1
                    seen_open = True
                elif ch == "}":
                    depth -= 1
            if seen_open and depth == 0:
                return start, j
            if not seen_open and lines[j].rstrip().endswith(";"):
                return start, j
        return start, len(lines) - 1
    return None


def main(argv):
    apply = "--apply" in argv
    args = [a for a in argv[1:] if a != "--apply"]
    path, names = args[0], args[1:]
    lines = open(path, encoding="utf-8").read().splitlines(keepends=True)
    spans = []
    for name in names:
        r = find_range(lines, name)
        if not r:
            print(f"  {name}: NOT FOUND in {path}")
            continue
        start, end = r
        # swallow one trailing blank line so the file does not accumulate gaps
        if end + 1 < len(lines) and lines[end + 1].strip() == "":
            end += 1
        spans.append((start, end, name))
        print(f"  {name}: lines {start + 1}-{end + 1} ({end - start + 1} lines)")
    if not apply:
        print("  (dry run — pass --apply to remove)")
        return 0
    for start, end, _ in sorted(spans, reverse=True):
        del lines[start:end + 1]
    open(path, "w", encoding="utf-8").write("".join(lines))
    print(f"  removed {len(spans)} declaration(s) from {path}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
