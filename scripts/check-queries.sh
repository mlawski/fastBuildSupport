#!/usr/bin/env bash
# Bash twin of check-queries.ps1 — same checks, same thresholds, same exit code.
#
# Usage:
#   ./scripts/check-queries.sh [GRAMMAR_DIR]
#   GRAMMAR_DIR=/path/to/tree-sitter-fastbuild ./scripts/check-queries.sh
#
# Without GRAMMAR_DIR the grammar commit pinned in extension.toml is cloned
# (or checked out) into ../_grammar — exactly like the PowerShell version.
#
# Note: no `set -e` here (like $ErrorActionPreference = 'Continue' in the .ps1):
# tree-sitter writes parser-directory warnings to stderr and we count failures
# ourselves instead of aborting on the first non-zero exit.
set -u
shopt -s nullglob

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

GRAMMAR_DIR="${1:-${GRAMMAR_DIR:-}}"
QUERY_DIR="$ROOT/languages/fastbuild"
FIXTURE_DIR="$ROOT/test/fixtures"

: "${CC:=gcc}"; export CC

if [ -z "$GRAMMAR_DIR" ]; then
    # default: check out exactly the grammar commit that extension.toml pins
    GRAMMAR_DIR="$ROOT/_grammar"
    toml="$ROOT/extension.toml"
    repo=$(sed -n 's/^[[:space:]]*repository[[:space:]]*=[[:space:]]*"\([^"]*tree-sitter-fastbuild[^"]*\)".*/\1/p' "$toml" | head -n1)
    rev=$(sed -n 's/^[[:space:]]*rev[[:space:]]*=[[:space:]]*"\([0-9a-f]\{40\}\)".*/\1/p' "$toml" | head -n1)
    if [ -z "$repo" ] || [ -z "$rev" ]; then
        echo "FAIL: could not read grammar repository/rev from extension.toml" >&2
        exit 1
    fi
    if [ ! -d "$GRAMMAR_DIR" ]; then git clone "$repo" "$GRAMMAR_DIR" >/dev/null; fi
    git -C "$GRAMMAR_DIR" fetch --all --tags --quiet
    git -C "$GRAMMAR_DIR" checkout --quiet "$rev"
fi

list="${TMPDIR:-/tmp}/fb-fixtures.txt"
find "$FIXTURE_DIR" -maxdepth 1 -type f -name '*.bff' -exec realpath {} + | sort > "$list"

min_captures() {
    case "$1" in
        highlights)  echo 100 ;;
        outline)     echo 5 ;;
        brackets)    echo 10 ;;
        indents)     echo 5 ;;
        overrides)   echo 5 ;;
        textobjects) echo 5 ;;
        runnables)   echo 3 ;;
        redactions)  echo 1 ;;
        *)           echo "" ;;
    esac
}

failed=0
for q in "$QUERY_DIR"/*.scm; do
    name="$(basename "$q")"
    out="$(mktemp)"
    tree-sitter query -p "$GRAMMAR_DIR" "$q" --paths "$list" >"$out" 2>&1
    count="$(grep -o 'capture: ' "$out" | wc -l)"
    min="$(min_captures "$(basename "$q" .scm)")"
    if grep -qE 'Query compilation failed|Query error' "$out"; then
        echo "FAIL $name: $(grep -m1 -E 'Query compilation failed|Query error' "$out")"
        failed=$((failed + 1))
    elif [ -n "$min" ] && [ "$count" -lt "$min" ]; then
        echo "FAIL $name: only $count captures (min $min)"
        failed=$((failed + 1))
    else
        printf 'ok   %-18s %5d captures\n' "$name" "$count"
    fi
    rm -f "$out"
done
exit "$failed"