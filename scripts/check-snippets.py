#!/usr/bin/env python3
"""Expand snippet placeholders and parse-check every snippet with the grammar.

Usage:
  python3 scripts/check-snippets.py snippets/fastbuild.json [GRAMMAR_DIR]
  GRAMMAR_DIR=/path/to/tree-sitter-fastbuild python3 scripts/check-snippets.py snippets/fastbuild.json

With GRAMMAR_DIR the given grammar checkout is used (tree-sitter rebuilds the
parser as needed); without it, run from inside a grammar checkout so
tree-sitter can discover the language from the working directory.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

GRAMMAR_ARG = sys.argv[2] if len(sys.argv) > 2 else os.environ.get("GRAMMAR_DIR", "")

if shutil.which("tree-sitter") is None:
    print("FAIL: tree-sitter not found on PATH", file=sys.stderr)
    sys.exit(1)

with open(sys.argv[1], encoding="utf-8") as f:
    snips = json.load(f)
out = tempfile.mkdtemp()
paths = []
for name, s in snips.items():
    body = s["body"] if isinstance(s["body"], str) else "\n".join(s["body"])
    body = re.sub(r"\$\{\d+:([^}]*)\}", r"\1", body)  # ${1:default} -> default
    body = re.sub(r"\$\d+", "", body)  # $0, $2 -> ""
    p = os.path.join(out, re.sub(r"\W+", "_", name) + ".bff")
    with open(p, "w", encoding="utf-8", newline="\n") as f:
        f.write(body + "\n")
    paths.append(p)
listf = os.path.join(out, "list.txt")
with open(listf, "w", encoding="utf-8", newline="\n") as f:
    f.write("\n".join(paths) + "\n")
print("expanded:", len(paths), "snippets")
cmd = ["tree-sitter", "parse", "--quiet", "--stat"]
if GRAMMAR_ARG:
    cmd += ["-p", GRAMMAR_ARG]
cmd += ["--paths", listf]
# check=False on purpose: print tree-sitter's own output and exit with its
# return code instead of raising on a non-zero exit.
r = subprocess.run(cmd, capture_output=True, text=True, check=False)
result = (r.stdout + r.stderr).strip()
print(result)
if r.returncode != 0 and "No language found" in result:
    print("hint: pass the grammar checkout as the second argument (or set GRAMMAR_DIR)",
          file=sys.stderr)
sys.exit(r.returncode)