---
type: decision
status: accepted
date: 2026-12-12
deciders: [skogix]
supersedes: []
superseded_by: []
concerns: [mise layout, homes]
source: mise/homes/README.md
review: done
---

# Keep the base in /etc and each person's config in their own home

## Context

The setup has to serve skogix, other people and agents, each with a full home. The shared mise config held everything and was written for one person (`/home/skogix` in about a dozen places). A first try linked base files into each home, and then nobody could version their own copy of such a file.

## Decision

Three layers: machine, base home, person. The machine and base parts live in `/etc`, in each program's own system-wide place (`/etc/mise`, `/etc/gitconfig`, `/etc/zsh`, ...). A person's own file sits at its normal path in `~/.config`, versioned by them, and a repo's config goes on top of that. Nothing from the base is placed in a home.

Skogix's example: `/etc/skogai/myconfig.json` is the base, `~/.config/skogai/myconfig.json` is yours, `.skogai/config/myconfig.json` is the repo's.

## Consequences

- Changing the base needs admin rights, and reaches every home at once.
- A home with nothing of its own works.
- Programs with no system-wide file (atuin, starship) get nothing from the base; their config is the person's.
- `split-config-per-environment.md` still says which machine is which, but for `/etc/mise`; a person's own config needs reviewing against this.
