---
type: decision
status: proposed
date: 2026-11-21
deciders: [skogix]
supersedes: []
superseded_by: []
concerns: [mise agents]
source: mise/bootstrap.md:103-109
review: needed
---

# Install Claude Code from mise only

> Proposed: extracted on 2026-12-12 from `mise/bootstrap.md:103-109`. Needs review before it's accepted.

## Context

Claude Code was installed twice: by mise (declared `latest` by Omarchy's `/etc/mise/conf.d/omarchy-tools.toml`) and by the native installer (`~/.local/bin/claude`, 1 GB, an older version than mise's).

## Decision

Claude Code comes from mise only; the native installer's copy was removed. Same rule as `prefer-mise-over-pacman`.

## Consequences

- Update with `mise up claude`, not `claude update`.
- `installMethod` in `~/.claude.json` still says `native`.
