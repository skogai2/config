---
type: decision
status: proposed
date: 2026-10-18
deciders: [unrecorded]
supersedes: []
superseded_by: []
concerns: [mise dotfiles]
source: mise/dotfiles.md:48-61
review: needed
---

# Track dotfiles in place with mise history

> Proposed: extracted on 2026-12-12 from `mise/dotfiles.md:48-61`. Needs review before it's accepted.
> The page doesn't record who decided; `deciders` is `unrecorded`.

## Context

`~/.config` was versioned through symlinks into a separate `~/.dotfiles` git repo (the stow-style setup). mise saves a symlink as a link, so tracking needs real files at the live path.

## Decision

mise history is the versioning for `~/.config`, tracked in place by path rules (`mode = "track"`). Deploy modes (symlink/copy/template) aren't used.

## Consequences

- The 52 `~/.config/<app>` symlinks were replaced by their directories.
- A `[dotfiles]` entry without `mode = "track"` is a symlink deploy and gets applied over the live file (rule in `mise/dotfiles.md`).
- Fresh machine: `mise bootstrap --adopt <origin>`. The page still names the old origin `skogai2/.dotfiles`; it's `skogai/.dotfiles` since 2026-12-04.
- Related open decision: skogai2/config#7 (track-only vs symlink/copy/template modes).
