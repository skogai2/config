---
type: decision
status: proposed
date: 2026-11-11
deciders: [skogix]
supersedes: []
superseded_by: []
concerns: [mise packages]
source: mise/bootstrap.md:78-101
review: needed
---

# Prefer mise over pacman for tools mise manages

> Proposed: extracted on 2026-12-12 from `mise/bootstrap.md:78-101`. Needs review before it's accepted.

## Context

Tools were installed twice, by pacman and by mise, and which one ran depended on PATH.

## Decision

When mise manages a tool, the pacman copy goes, unless something needs it. Removed and declared `absent` (done 2026-11-20): `herdr`, `podlet`, `termix-bin`, `fzf`, `lazygit`, `ripgrep`, `starship`, `zoxide`; `atuin` was already gone. Kept, each with its reason: `cloudflared`, `python`, `nodejs-lts-jod`, `lua`, `jq`, `gum`, `podman`, `ruby`/`rubygems`, `dotnet-host`, `luarocks` (table in the source).

## Consequences

- The session PATH puts mise's shims before `/usr/bin`, so Omarchy's scripts get mise's copies in the session; root, TTY logins without mise and system units don't see them at all.
- mise itself is the exception since 2026-12-06 (`install-mise-from-pacman`).
