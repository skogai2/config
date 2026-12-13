---
type: decision
status: proposed
date: 2026-11-11
deciders: [skogix]
supersedes: []
superseded_by: []
concerns: [mise]
source: mise/SKOGAI.md:99-105
review: needed
---

# Use mise from ~/.local/bin, not pacman

> Proposed: extracted on 2026-12-12 from `mise/SKOGAI.md:99-105`. Needs review before it's accepted.
> The page marks this superseded on 2026-12-06 by `install-mise-from-pacman`. Not linked as `superseded_by` yet: both records are proposed, and the link is set with `skogai decisions supersede` once they're reviewed.
> 2026-12-14: skogix chose this again (`mise/SKOGAI.md`, own mise first), but pacman's copy now stays for root and other accounts.

## Context

Two copies of mise were installed: `~/.local/bin/mise` (the shims pointed at it) and pacman's `/usr/bin/mise` (2026.10.17, self-update disabled). Anything with its own PATH (systemd units, MCP configs, command wrappers) could pick the other one; the wrappers made by `/usr/bin/mise` ran an old mise that warned about lockfile version 4.

## Decision

The `~/.local/bin` copy wins. Pacman's mise was removed on 2026-11-20 and declared `absent`.

## Consequences

- One mise in the user's PATH, updated with `mise self-update`.
- Command wrappers had to be relinked by hand to `~/.local/bin/mise`.
