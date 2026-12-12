---
type: decision
status: proposed
date: 2026-11-30
deciders: [unrecorded]
supersedes: []
superseded_by: []
concerns: [mise layout]
source: mise/layout.md:14-50
review: needed
---

# Split mise config into a shared base and one file per environment

> Proposed: extracted on 2026-12-12 from `mise/layout.md:14-50`. Needs review before it's accepted.
> `layout.md` is a plan page with no recorded decider; `deciders` is `unrecorded`.

## Context

Syncing everything 1-to-1 between machines broke down: Omarchy refreshes overwrote shared files, plaintext tokens rode along into the shared history, and one invalid entry from the workstation paused all sharing (15 conflicts, 2026-11-29..30).

## Decision

One shared `~/.config/mise/config.toml` for what every environment gets, one `config.<env>.toml` per environment (`laptop`, `workstation`, later `container`, `remote`), and `miserc.local.toml` (`env = ["<env>"]`, never tracked) to say which environment a machine is. Origin connection and per-machine overrides go in untracked `config.local.toml`; secrets in untracked `*.secret.env` until fnox. Files that differ per machine use `variants`.

## Consequences

- Anything not declared is not tracked; the laptop was rebuilt from an empty `[dotfiles]` and groups are declared one at a time.
- Not verified at the time: what a pull does with a file only another env declares; `profile` variants chosen through `miserc.local.toml`.
- Open issue skogai2/config#5 compares this with `conf.d/` fragments.
