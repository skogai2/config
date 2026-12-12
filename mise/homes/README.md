---
permalink: config/mise/homes
type: plan
---

# homes: one machine, many homes

Status: **proposed, proven in a container 2026-12-12** (`mise/homes/try`,
mise 2026.12.6). Nothing here is installed on a real machine.

Asked by skogix 2026-12-12: a real config setup for the workstation and the
user machines, for "me, other people and agents", with "full userspace home
folder setups -- including agents". A home is one user on one host
(`skogai2/claude-home`, `AGENTS.md`).

## the three layers

| layer | lives in | changed by | holds |
|---|---|---|---|
| machine | `/etc/mise/config.toml`, `config.<machine>.toml`, `miserc.toml` picks which | root | packages, accounts, system services |
| base home | `/etc/mise/config.toml` (`[tools]`, `[env]`, `[dotfiles]`), sources in `/etc/mise/home/` | root | what every home gets; no one's name, path or key |
| person | `~/.config/mise/config.toml` + that person's own repo | its owner | own files, tools, keys, identity |

mise reads `/etc/mise` for every user, below their own config, so `~` in a
base `[dotfiles]` entry is the home of whoever runs it. Omarchy owns the
directory and `conf.d/`; our files sit beside them.

## what was shown

`mise/homes/try` checks all of it and needs only podman:

- As root, one `mise bootstrap` creates the accounts, group and package.
- Each user then runs a plain `mise bootstrap`, with no root, and gets the base home.
- Tools installed with `mise install --system` are shared, not copied per
  home. A person can still pin another version.
- claude can't read skogix's home or change the base.
- A change to the base reaches every home. Linked files change at once.

## rules that came out of it

- **Two layers can't both declare the same file, if one tracks it.** A
  `track` entry in a home doesn't replace the base's symlink entry:
  bootstrap stops with `refusing to overwrite existing files`. So a base
  file reads an add-on file that the person owns (`.zshenv` →
  `.zshenv.local`, `git/config` → `git/local`), and the person tracks that.
- A person can replace a base file with a `symlink` or `copy` entry of
  their own for the same path. They then stop getting base changes to it.
- If the machine is behind (a new package in `/etc/mise`), an ordinary
  user's plain `mise bootstrap` fails asking for sudo. Admin applies the
  machine first, or the user runs `--only dotfiles,tools`.
- `env` in a user's own `miserc.local.toml` replaces the machine's list, so
  homes shouldn't set it (from mise's docs, not tested).

## not tried yet

- How `/etc/mise` gets its files from the repo (the test copies them).
- Omarchy's desktop files, user services, secrets, and creating an agent's
  own keys.
