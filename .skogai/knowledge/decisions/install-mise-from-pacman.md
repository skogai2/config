---
type: decision
status: proposed
date: 2026-12-06
deciders: [skogix]
supersedes: []
superseded_by: []
concerns: [mise]
source: mise/SKOGAI.md:73-97 (issue skogai2/config#3)
review: needed
---

# Install mise from pacman's mise-bin

> Proposed: extracted on 2026-12-12 from `mise/SKOGAI.md:73-97`. Needs review before it's accepted.
> Would supersede `use-mise-from-local-bin` once both are reviewed.
> 2026-12-14: skogix went back to `~/.local/bin/mise` (`mise/SKOGAI.md`, own mise first). Pacman's copy stays only for root and other accounts.

## Context

`use-mise-from-local-bin` picked `~/.local/bin/mise` because pacman's copy lagged. By 2026-12 pacman's copy no longer lags (`extra/mise` 3 days behind, `omarchy/mise-bin` 1 day), Omarchy lists `mise-bin` in its base packages, and `omarchy-fish`/`omarchy-zsh` require `mise`. Two copies split by context: the desktop PATH has `~/.local/bin` before `/usr/bin`, Omarchy's SSH PATH has it after.

## Decision

mise comes from pacman (`mise-bin` from Omarchy's `omarchy` repo), as long as PATH is managed: one `mise` on PATH, owned by a package, and every shim, command wrapper and `dev.mise.*` unit names it (the `mise-binary` health check). Declared in `config.workstation.toml`, because that repo exists only on Omarchy machines. `~/.local/bin/mise` is deleted.

## Consequences

- Update with `pacman -Syu`, never `mise self-update`.
- The shared `config.toml` must not declare `"pacman:mise"` absent: `mise-bin` provides `mise`, so the entry would uninstall it.
- Open at the time: the laptop (same steps), and `bin/testbox` still installs mise to `~/.local/bin` (plain Arch has no omarchy repo; `extra/mise` would do).
- `machine/SKOGAI.md` still describes the opposite (`~/.local/bin` first in the health service PATH); fix it once this is accepted.
