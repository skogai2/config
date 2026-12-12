---
type: decision
status: proposed
date: 2026-11-29
deciders: [unrecorded]
supersedes: []
superseded_by: []
concerns: [mise dotfiles]
source: mise/dotfiles.md:67-89
review: needed
---

# Manual-save for files that tools overwrite

> Proposed: extracted on 2026-12-12 from `mise/dotfiles.md:67-89`. Needs review before it's accepted.
> The page doesn't record who decided; `deciders` is `unrecorded`.

## Context

Omarchy refreshes and updates reset some files from templates (`omarchy-refresh-hyprland` on 2026-11-22 and 2026-11-29; the 4.6.0rc1 update reset `keys.json`, `mimeapps.list`, `shell.json`). The watcher saved each overwrite as the latest checkpoint and synced it to the other machine.

## Decision

Files that tools overwrite are `autosave = false` (manual-save): the watcher never saves them, so an overwrite stays an unsaved change. Entries: `hypr/{bindings,input,looknfeel}.lua`, `hypr/monitors.lua`, `herdr-app/keys.json`, `mimeapps.list`, `omarchy/shell.json`.

## Consequences

- Keep a deliberate edit with `mise dot save <path>`; undo an overwrite with `mise dot rollback <path>`.
- A plain `mise dot save` (no path) saves them too; agents save with a path.
- `dot-unsaved` in `mise/health` fails when one of them changed since its last save.
- After the 2026-11-30 layout rebuild, check which of these entries are still declared.
