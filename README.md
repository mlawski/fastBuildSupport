# fastBuildSupport

Zed extension for [FASTBuild](https://fastbuild.org) (`.bff`) support: syntax
highlighting, outline, snippets and build tasks.

Purely declarative (TOML + tree-sitter queries + JSON) — nothing to compile.
Grammar: [mlawski/tree-sitter-fastbuild](https://github.com/mlawski/tree-sitter-fastbuild),
pinned by commit SHA (`rev`) in [`extension.toml`](extension.toml).

## Features

> **Status: TBA.** `0.0.1` is scaffold only — none of the features below are
> implemented yet. They land step by step, and this list will be updated as they ship.

- Syntax highlighting (comments, strings, preprocessor, functions, properties)
- Outline: targets, functions, `#define`s, top-level variables
- Bracket matching, auto-close, auto-indent, toggle comment
- Snippets: target types (`library`, `executable`, …) and preprocessor (`#if`, `#include`, …)
- Tasks: `fbuild` build targets

## Installation

### Dev install (from source)

1. Clone this repository.
2. In Zed: command palette → **`zed: install dev extension`** → choose this folder.
   The first install downloads the WASI SDK and compiles the grammar at the pinned `rev`
   (needs internet; can take a minute).
3. After changes: command palette → **`zed: reload extensions`**.

Zed generates `grammars/` and `extension.wasm` inside this folder — both are gitignored.
If an install fails, run `zed --foreground` (or command palette → `zed: open log`) to see
the real error.

### From the extension list

Not published yet.

## Settings recipes

_None yet — tasks and snippets land in later steps._

## License

MIT © Marcin Lawski — see [LICENSE](LICENSE).