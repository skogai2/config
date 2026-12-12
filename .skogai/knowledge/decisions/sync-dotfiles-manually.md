---
type: decision
status: proposed
date: 2026-11-30
deciders: [unrecorded]
supersedes: []
superseded_by: []
concerns: [mise dotfiles layout]
source: mise/layout.md:47-50, 104-110
review: needed
---

# Sync dotfiles history manually

> Proposed: extracted on 2026-12-12 from `mise/layout.md:47-50,`. Needs review before it's accepted.
> The page doesn't record who decided; `deciders` is `unrecorded`.

## Context

Automatic sync published overwrites and plaintext secrets to the shared origin before anyone saw them, and one bad entry paused sharing for every machine.

## Decision

`history.sync` is `manual` per machine (`[settings.history] sync = "manual"` in `config.local.toml`): the laptop since 2026-11-30, the workstation since joining `skogai/.dotfiles` on 2026-12-04. The watcher still saves locally.

## Consequences

- Nothing reaches the origin until someone runs `mise dot sync`; machines drift until then.
- `dot-sync` in `mise/health` reports publish errors.
