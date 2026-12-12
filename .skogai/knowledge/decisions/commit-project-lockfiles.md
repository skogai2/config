---
type: decision
status: proposed
date: 2026-11-20
deciders: [skogix]
supersedes: []
superseded_by: []
concerns: [mise lock]
source: mise/lock.md:17-22
review: needed
---

# Commit project lockfiles with mise.toml

> Proposed: extracted on 2026-12-12 from `mise/lock.md:17-22`. Needs review before it's accepted.

## Context

Projects need reproducible tool versions; mise writes `mise.lock` (version, URL, checksum, provenance per tool and platform).

## Decision

Project lockfiles are committed with `mise.toml` (e.g. `~/Work`, skogai/monorepo), together with `.mise/locks/`, where aube keeps the dependency locks `mise.lock` points at for `npm:` tools.

## Consequences

- `gh` follows `latest` in the monorepo too (skogai/monorepo#110), matching Omarchy's entry and the global config.
- Lockfile revisions: rev 5 can't be read by older mise; `mise lock --upgrade` converts.
