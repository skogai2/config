---
type: decision
status: proposed
date: 2026-12-04
deciders: [skogix]
supersedes: []
superseded_by: []
concerns: [secrets mise]
source: mise/layout.md:121-124
review: needed
---

# Run fnox on its default profile

> Proposed: extracted on 2026-12-12 from `mise/layout.md:121-124`. Needs review before it's accepted.

## Context

The workstation's fnox config had its secrets under `[profiles.skogix]`, and `FNOX_PROFILE=skogix` was set; the new dotfiles repo replaced `fnox.toml` with `fnox/config.toml`.

## Decision

No `FNOX_PROFILE`: fnox runs on its default profile. The secrets moved into the default `[secrets]`/`[files]` of `fnox/config.toml`.

## Consequences

- One profile to reason about on every machine.
- Anything still setting `FNOX_PROFILE=skogix` fails with `Profile 'skogix' not found` (open item in `mise/layout.md`).
- Related open issue: skogai2/config#12 (fnox and mise integration).
