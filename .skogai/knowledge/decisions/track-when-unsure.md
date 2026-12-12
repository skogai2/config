---
type: decision
status: proposed
date: 2026-10-30
deciders: [unrecorded]
supersedes: []
superseded_by: []
concerns: [mise dotfiles coverage]
source: mise/dotfiles.md:62-65 (also PROJECT.md, section 2)
review: needed
---

# Track when unsure, trim the noise within the hour

> Proposed: extracted on 2026-12-12 from `mise/dotfiles.md:62-65`. Needs review before it's accepted.
> The page doesn't record who decided; `deciders` is `unrecorded`.

## Context

Coverage meant deciding for every `~/.config` entry whether it's config. Many weren't obvious from the name.

## Decision

When unsure whether something is config, track it, then trim the noise within the hour. Config outside `~/.config` is tracked in place too, with the same path rules.

## Consequences

- Faster coverage, at the cost of noise and secrets reaching history before they're trimmed (several leaks later needed history rewrites).
- The 2026-11-30 layout rebuild went the other way: start from an empty `[dotfiles]` and declare groups one at a time. Review whether this rule still holds.
