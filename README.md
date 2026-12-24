# fish-dir-history

Per-directory command history and aliases for fish. Every directory keeps its
own list of recent/common commands, some of which can be pinned or given a
callable alias name. Up/Down arrow search a merged pool of that directory's
entries plus fish's normal history.

## Install

```fish
fisher install ~/src/fish-dir-history
```

(or wherever this repo lives — it's installed from a local path, not a remote
package, so `fisher update` re-copies from that path rather than pulling from
the network).

## How it works

- Every command you run gets recorded into a per-directory store under
  `$XDG_DATA_HOME/fish-dir-history` (falls back to `~/.local/share`), keyed by
  the directory's real (symlink-resolved) path — no files are written into
  your project directories.
- Each directory has two settings: `size` (how many non-pinned entries it
  keeps, default 50) and `include-subdirs` (whether commands run in *any*
  descendant directory also get recorded into this directory's list, default
  `false`). A directory always records its own commands regardless of this
  setting.
- Once a directory exceeds its `size`, the newest `recent_pct`% (default 30) of
  the non-pinned slots are kept by last use and the rest by frequency. Pinned entries and
  aliases are never evicted.
- Up/Down arrow are rebound to search fish's real history *and* the current
  directory's entries together (this session's commands first, then the
  directory's, then the rest of history), while multi-line editing and the tab-completion pager still
  behave exactly like stock fish (those cases are passed straight through).
- Aliases are real callable fish functions, scoped to the directory (and any
  descendant that aggregates into it) — they're defined when you `cd` in and
  erased when you `cd` out, so they don't pollute your global command
  namespace. A name that would shadow an existing command/builtin/binary is
  refused rather than silently overriding it.

## CLI

```
dir-history size [N]                    get/set this directory's entry cap
dir-history include-subdirs [true|false] get/set whether descendants aggregate here
dir-history list [--dir PATH] [--all]   show recorded/pinned entries
dir-history alias <name> <command...>   create/update a directory-scoped alias
dir-history alias --remove <name>       remove an alias
dir-history alias --list                list this directory's aliases
dir-history save [command...]           pin a command (defaults to the previous one)
dir-history reload                      re-read config/aliases for the current directory
dir-history status                      show resolved config and data paths
```

## Hotkey

`Alt+S` (default) pins whatever's currently typed on the command line, or —
if the line is empty — the last command you ran, into the current
directory's list. Configurable via the `dir_history_hotkey` universal
variable (fish bind-key escape syntax, e.g. `\es` for Alt+S).

## Configuration

Universal variables, set on first install and yours to change any time:

```fish
set -U dir_history_default_size 50
set -U dir_history_default_recent_pct 30
set -U dir_history_default_include_subdirs false
set -U dir_history_hotkey \es
```

## Known limitations

- Storage is centralized only for now (no per-directory dotfile mode).
- The merged Up/Down search matches substrings; it doesn't fuzzy-match (use
  `ctrl-r`/fzf for that).
- Two fish sessions recording into the same directory at the same instant
  can race (a lost increment or a transient duplicate line at worst,
  self-healing on the next eviction pass) — not an issue for normal
  single-session use.
- An alias body is a single command string passed through `eval`; it's not
  meant for multi-stage pipelines.
