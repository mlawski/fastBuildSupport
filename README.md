# fastBuildSupport

Zed extension for [FASTBuild](https://fastbuild.org) (`.bff`) support: syntax
highlighting, outline, snippets and build tasks.

Purely declarative (TOML + tree-sitter queries + JSON) — nothing to compile.
Grammar: [mlawski/tree-sitter-fastbuild](https://github.com/mlawski/tree-sitter-fastbuild),
pinned by commit SHA (`rev`) in [`extension.toml`](extension.toml).

## Features

> **Status:** highlighting, outline and the editing aids are implemented and
> verified against the pinned grammar; the `fbuild` build task ships with this
> repo (its Zed-side loading will be confirmed at dev-install). Snippets are still
> **TBA** — they land in the next step.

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

## Build tasks

The extension ships `fbuild` language tasks: a gutter ▶ next to every buildable
target (`Library( 'core' )` → `fbuild core -ide -summary`) plus four `task: spawn`
entries (build / rebuild target, current file as config, show targets).

If tasks do not show up in your project, or your BFF file is not at the worktree
root, use a project-level `.zed/tasks.json` instead — it works regardless:

```jsonc
// .zed/tasks.json  (project root, next to fbuild.bff)
[
  { "label": "fbuild all",        "command": "fbuild", "args": ["all", "-ide", "-summary"], "cwd": "$ZED_WORKTREE_ROOT" },
  { "label": "fbuild all -cache", "command": "fbuild", "args": ["all", "-cache"],          "cwd": "$ZED_WORKTREE_ROOT" },
  { "label": "fbuild clean all",  "command": "fbuild", "args": ["all", "-clean"],           "cwd": "$ZED_WORKTREE_ROOT" },
  { "label": "fbuild compdb",     "command": "fbuild", "args": ["-compdb", "all"],          "cwd": "$ZED_WORKTREE_ROOT" }
]
```

Notes:

- After `fbuild -compdb <target>`, `compile_commands.json` appears in the worktree
  root — clangd can use it for C/C++ navigation (planned together with the
  language server).
- BFF not at the worktree root? Pass `-config path/to/fbuild.bff` — `fbuild` does
  **not** search parent directories.

## Settings recipes

_None yet — snippets land in the next step._

## License

MIT © Marcin Lawski — see [LICENSE](LICENSE).