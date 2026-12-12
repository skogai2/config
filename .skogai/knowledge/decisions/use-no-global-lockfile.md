---
type: decision
status: proposed
date: 2026-11-20
deciders: [skogix]
supersedes: []
superseded_by: []
concerns: [mise lock]
source: mise/lock.md:11-16
review: needed
---

# Use no global mise lockfile

> Proposed: extracted on 2026-12-12 from `mise/lock.md:11-16`. Needs review before it's accepted.

## Context

`mise lock --global` writes `~/.config/mise/mise.lock` and `/etc/mise/mise.lock`, all or nothing, and fails here on platforms, npm trust policy and more (details in `mise/lock.md`). `locked = false`, so nothing needs a global lockfile.

## Decision

No global lockfile. Omarchy's tools follow `latest` with 4h auto-updates, which a lockfile would fight.

## Consequences

- Global tool versions float.
- Open issue skogai2/config#6 revisits this.
