#!/usr/bin/env python3
"""zombie-scan — find Zig code nothing reaches, so trimming is a list and not a hunch.

A ZOMBIE is a declaration whose only mention is its own definition (or a module no
file imports). A GHOST is retired code still being booted; a ROACH is code side-stepped
rather than removed. This tool only finds the first kind; the ledger records all three.

Usage:  zombie-scan.py REPO [REPO ...] [--json out.json]
Exit 0 always — this is an inventory, not a gate.
"""
import collections
import json
import os
import re
import sys

ZIG = re.compile(r"\.zig$")
#  (indent)(pub )?(fn|const|var) name  followed by ( or =  — a declaration, not a use.
DECL = re.compile(r"^(\s*)(pub\s+)?(fn|const|var|test)\s+([A-Za-z_][A-Za-z0-9_]*)[\s(=]")
IMPORT = re.compile(r'@import\("([^"]+)"\)')


def strip_noise(text):
    """Drop line comments and /// docs so prose mentions never count as references.
    Block strings and nested comments are rare enough in these trees to ignore."""
    out = []
    for line in text.splitlines():
        # keep code before a trailing //, drop the comment
        idx = line.find("//")
        out.append(line if idx < 0 else line[:idx])
    return "\n".join(out)


def collect(repo):
    files = []
    for root, dirs, names in os.walk(repo):
        dirs[:] = [d for d in dirs
                   if d not in (".git", "zig-cache", ".zig-cache", ".zig-cache-bak", "zig-out",
                                "zig-pkg", "node_modules", "cache")
                   and not os.path.join(root, d).endswith("docs/archive")]
        for n in names:
            if ZIG.search(n) and "/protocol/" not in os.path.join(root, n):
                files.append(os.path.join(root, n))
    return sorted(files)


def main(argv):
    repos = [a for a in argv[1:] if not a.startswith("--")]
    out_json = None
    if "--json" in argv:
        out_json = argv[argv.index("--json") + 1]
        repos = [r for r in repos if r != out_json]

    report = {}
    for repo in repos:
        repo = os.path.abspath(repo).rstrip("/")
        files = collect(repo)
        texts = {}
        for f in files:
            try:
                texts[f] = strip_noise(open(f, encoding="utf-8", errors="replace").read())
            except OSError:
                continue

        # one token pass per file, then O(1) lookups: identifier -> count per file
        ident = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")
        counts = {f: collections.Counter(ident.findall(t)) for f, t in texts.items()}
        total_refs = collections.Counter()
        for c in counts.values():
            total_refs.update(c)

        dead_decls = []
        private_decls = []
        for f, text in texts.items():
            rel = os.path.relpath(f, repo)
            lines = text.splitlines()
            for i, line in enumerate(lines, 1):
                m = DECL.match(line)
                if not m:
                    continue
                indent, is_pub, kind, name = m.group(1), bool(m.group(2)), m.group(3), m.group(4)
                if name in ("main", "test"):
                    continue
                mine = counts[f][name]
                total = total_refs[name]
                elsewhere = total - mine
                # one occurrence == the declaration itself
                if total <= 1:
                    dead_decls.append({
                        "name": name, "kind": kind, "pub": is_pub,
                        "where": f"{rel}:{i}", "refs_total": total, "refs_elsewhere": 0,
                        "verdict": "DEAD",
                    })
                elif elsewhere == 0 and not is_pub:
                    private_decls.append({
                        "name": name, "kind": kind, "pub": False,
                        "where": f"{rel}:{i}", "refs_total": total, "refs_elsewhere": 0,
                        "verdict": "PRIVATE (used only inside its own file)",
                    })

        # module-level: a .zig file nothing imports is a whole-file zombie
        imported = set()
        for t in texts.values():
            for m in IMPORT.finditer(t):
                imported.add(os.path.basename(m.group(1)))
                imported.add(m.group(1))
        # build.zig names some files as roots (separate executables, test runners) in
        # plain strings, not @import — those are reachable and must not read as orphans.
        quoted = set()
        for t in texts.values():
            for m in re.finditer(r'"([^"\n]+\.zig)"', t):
                quoted.add(os.path.basename(m.group(1)))
                quoted.add(m.group(1))
        orphans = []
        for f in files:
            base = os.path.basename(f)
            rel = os.path.relpath(f, repo)
            if base in ("main.zig", "build.zig", "root.zig"):
                continue
            if base in imported or rel in imported:
                continue
            if base in quoted or rel in quoted:
                continue
            # a file with tests-only content still counts as reachable if imported by name
            orphans.append({"file": rel, "verdict": "ORPHAN FILE (nothing @imports it)"})

        report[repo] = {"files": len(files), "dead": dead_decls,
                        "private": private_decls, "orphans": orphans}

    for repo, r in report.items():
        print(f"\n=== {repo}  ({r['files']} zig files)")
        print(f"--- ORPHAN FILES: {len(r['orphans'])}")
        for o in sorted(r["orphans"], key=lambda x: x["file"]):
            print(f"    {o['file']}")
        print(f"--- DEAD DECLARATIONS: {len(r['dead'])}")
        for d in sorted(r["dead"], key=lambda x: x["where"]):
            print(f"    {d['where']:<48} {d['kind']:<5} {d['name']}")
        print(f"--- (private, used only in-file: {len(r['private'])})")

    if out_json:
        with open(out_json, "w", encoding="utf-8") as fh:
            json.dump(report, fh, indent=2)
        print(f"\njson -> {out_json}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
