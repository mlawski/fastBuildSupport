#!/usr/bin/env python3
"""Check every languages/fastbuild/*.scm against the fixtures with tree-sitter.

Exit code = number of failed queries.

Usage:
  ./scripts/check-queries.py [GRAMMAR_DIR]
  GRAMMAR_DIR=/path/to/tree-sitter-fastbuild ./scripts/check-queries.py

Without GRAMMAR_DIR the grammar commit pinned in extension.toml is cloned
(or checked out) into ../_grammar. Env overrides: GRAMMAR_DIR, QUERY_DIR,
FIXTURE_DIR and CC (default gcc).
"""
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

MIN_CAPTURES = {
    "highlights": 100,
    "outline": 5,
    "brackets": 10,
    "indents": 5,
    "overrides": 5,
    "textobjects": 5,
    "runnables": 3,
    "redactions": 1,
}

ROOT = pathlib.Path(__file__).resolve().parent.parent


def ensure_grammar(root):
    """Clone/checkout the grammar commit pinned in extension.toml into root/_grammar."""
    toml = (root / "extension.toml").read_text(encoding="utf-8")
    repo = re.search(r'repository\s*=\s*"([^"]*tree-sitter-fastbuild[^"]*)"', toml)
    rev = re.search(r'rev\s*=\s*"([0-9a-f]{40})"', toml)
    if not repo or not rev:
        print("FAIL: could not read grammar repository/rev from extension.toml",
              file=sys.stderr)
        sys.exit(1)
    gdir = root / "_grammar"
    steps = []
    if not gdir.is_dir():
        steps.append(["git", "clone", repo.group(1), str(gdir)])
    steps.append(["git", "-C", str(gdir), "fetch", "--all", "--tags", "--quiet"])
    steps.append(["git", "-C", str(gdir), "checkout", "--quiet", rev.group(1)])
    for cmd in steps:
        r = subprocess.run(cmd, capture_output=True, text=True, check=False)
        if r.returncode != 0:
            print(f"FAIL: {' '.join(cmd)}: {r.stderr.strip()}", file=sys.stderr)
            sys.exit(1)
    return gdir


def main():
    os.environ.setdefault("CC", "gcc")
    if shutil.which("tree-sitter") is None:
        print("FAIL: tree-sitter not found on PATH", file=sys.stderr)
        return 1
    grammar_arg = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("GRAMMAR_DIR", "")
    grammar = pathlib.Path(grammar_arg) if grammar_arg else ensure_grammar(ROOT)
    query_dir = pathlib.Path(os.environ.get("QUERY_DIR", ROOT / "languages" / "fastbuild"))
    fixture_dir = pathlib.Path(os.environ.get("FIXTURE_DIR", ROOT / "test" / "fixtures"))

    fixtures = sorted(fixture_dir.glob("*.bff"))
    tmp = pathlib.Path(tempfile.mkdtemp())
    listf = tmp / "fixtures.txt"
    with open(listf, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(str(p.resolve()) for p in fixtures) + "\n")

    failed = 0
    for q in sorted(query_dir.glob("*.scm")):
        r = subprocess.run(
            ["tree-sitter", "query", "-p", str(grammar), str(q),
             "--paths", str(listf)],
            capture_output=True, text=True, check=False,
        )
        out = r.stdout + r.stderr
        count = out.count("capture: ")
        minimum = MIN_CAPTURES.get(q.stem)
        err = re.search(r"^.*(Query compilation failed|Query error).*$", out, re.MULTILINE)
        if err:
            print(f"FAIL {q.name}: {err.group(0).strip()}")
            failed += 1
        elif minimum is not None and count < minimum:
            print(f"FAIL {q.name}: only {count} captures (min {minimum})")
            failed += 1
        else:
            print(f"ok   {q.name:<18} {count:>5} captures")
    return failed


if __name__ == "__main__":
    sys.exit(main())