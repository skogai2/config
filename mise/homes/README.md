---
permalink: config/mise/homes
type: reference
---

# homes: one machine, many homes

Status: **layout accepted by skogix 2026-12-12, proven in a container
(`mise/homes/try`, mise 2026.12.6), installed on the workstation
2026-12-12 18:42, and on the laptop (checked over `hc` 2026-12-25).
skogix-1080
followed 2026-12-25 (base and dotfiles, below).**
Decision: `.skogai/knowledge/decisions/layer-base-in-etc-person-in-home.md`.

A home is one user on one host, human or agent (`skogai2/claude-home`,
`AGENTS.md`). Every program reads its settings in this order, later on top:

| layer | place | changed by | holds |
|---|---|---|---|
| machine + base | `/etc` | admin | packages, accounts, shared tools, base git and shell settings; no one's name, path or key |
| person | `~/.config/...`, the normal path | its owner, in their own repo | own settings, tools, identity, keys |
| repo | `mise.toml`, `.git/config`, `.skogai/` | the repo | what that project needs |

Nothing from the base is placed inside a home, so a person just creates and
versions the ordinary file.

## files

- `machine/`: what becomes `/etc/mise`. `config.toml` is every machine,
  `config.omarchy.toml` the ones running Omarchy (packages),
  `config.workstation.toml`, `config.laptop.toml` and `config.1080.toml` only that one,
  `config.agents.toml` logins for the other agents, when named. `install` picks by writing
  `/etc/mise/miserc.toml`.
- `machine/files/`: written by `[bootstrap.files]` to `/etc/gitconfig`,
  `/etc/zsh/zshenv`, `/etc/zsh/zshrc`, `/etc/profile.d/skogai.sh`.
- `people/`: example homes for the test only. Real ones live in their
  owner's repo (`skogai/.dotfiles`, `skogai2/claude-home`).
- `deploy/`: where the files in `machine/` go, as `[bootstrap.files]`, so mise
  places them. Only `install` loads it; it never lands in `/etc`. A new file in
  `machine/` needs a line there (`tests/homes-install.test.sh` checks).
- `install`: `mise/homes/install omarchy workstation`, without sudo: mise asks for it
  where a step needs it (below). `--check` shows the plan only,
  `--check --on skogix-laptop omarchy laptop` the plan for another machine, through `hc`.
- `new`: `sudo mise/homes/new --key <file.pub> <user>...` gives an account its
  starting files: mise, git name, age key, fnox, ssh from this machine only.
  Adds what's missing, never overwrites; runs as the user inside the home.
  Declare the account with a login shell and run `install` first.
- `try`: the test, through `install`. Needs only podman.

## what runs as root (2026-12-25)

`install` runs mise as you, with this checkout's config only and none of your
own mise settings, shims or history. mise calls sudo itself for:

- accounts, pacman packages and the files in `/etc`
- putting each downloaded tool and its shim in `/usr/local/share/mise`
- node, python, fnox and worktrunk: `mise install --system` can't elevate for
  those (core and packslip tools), so `[bootstrap.tools.root]` in
  `deploy/config.toml` has mise install them as root, in a clean environment.
  Their versions are in both files; the test above compares them.

It uses `/usr/bin/mise`, not `~/.local/bin/mise`: the shared shims point at the
mise that made them. Tried with 2026.12.6 and 2026.12.16. `new` still wants sudo: it makes
other people's homes and doesn't run mise.

## how each program combines the layers

| program | base | person | together |
|---|---|---|---|
| mise | `/etc/mise/config.toml` | `~/.config/mise/config.toml` | per key, person wins |
| git | `/etc/gitconfig` | `~/.config/git/config` | per key, person wins |
| zsh | `/etc/zsh/zshenv`, `zshrc` | `~/.config/zsh/.zshenv`, `.zshrc` | both run, person last |
| fish | nothing added: `mise-bin` already activates mise for everyone | `~/.config/fish` | both run |
| readline | `/etc/inputrc` (Arch's) | `~/.inputrc` | person's replaces it |
| atuin, starship | none | `~/.config/...` | person only |

## gotchas

- Don't put a base file into homes with `[dotfiles]`. A person's `track`
  entry for the same path then stops bootstrap: `refusing to overwrite
  existing files` (tried 2026-12-12, first version).
- `track` in a home is fine with everything above.
- Tools are installed once for everyone, by `install`. A plain `mise bootstrap` in a home finds them.
- If the machine is behind (a new package in `/etc/mise`), a user's plain
  `mise bootstrap` fails asking for sudo. Apply the machine first.
- `user.useConfigOnly` is on: with no name of its own a home can't commit,
  rather than committing under a guessed name.
- Changing an existing user's primary group re-owns their files. Check
  `id <user>` before declaring one.
- The base `zshrc` runs `compinit`. A home that runs its own (oh-my-zsh)
  sets `skip_global_compinit=1` in `~/.config/zsh/.zshenv`. Without it
  skogix's new terminals went from 0.2 s to 1 s.
- A `miserc.local.toml` in a home hides the machine's parts from that user:
  its `env` replaces the one in `/etc/mise/miserc.toml`.
- skogix's shared `config.toml` leans on the base once slimmed: install the
  base on the laptop before `mise dot pull` there.

- `age-keygen` (1.4) makes post-quantum keys by default, and age refuses to mix
  those with classic ones: "Cannot encrypt to a recipient with labels". Use
  `-pq=false` (`new` does; claude's own bootstrap task doesn't, which matters
  only where it has to make a new key).

## the workstation

`mise/homes/install --check workstation`, before the install on 2026-12-12: 4 new files in `/etc`,
0 accounts or packages changed, none removed. `install` also writes
`/etc/mise/{config,config.workstation,miserc}.toml` and `files/`, and puts
the 15 shared tools in `/usr/local/share/mise`.

Undo: delete those, the 4 files in `/etc`, and `/usr/local/share/mise`
(absent before, checked 2026-12-12). No home is touched.

## skogix-1080

The extra desktop (GTX 1080 Ti, Omarchy), set up 2026-12-25. Its own part
because `laptop` declares `aldervall`, who has no account here (the plan stops
with `requires undeclared group`). `skogix` keeps primary group `skogix`.
What was done, in order:

1. Removed `omarchy-zsh` (requires fzf, starship, zoxide) and `docker`
   (conflicts with `podman-docker`) with the rest of the packages the plan
   removes: the install can't get past those two on its own.
2. `mise/homes/install omarchy 1080`. The plan has nothing left to do.
3. `config.local.toml` with `sync = "manual"` before the adopt (the shared
   default publishes), and `config.1080.toml`. No `miserc.local.toml`:
   `/etc/mise/miserc.toml` names the parts.
4. Adopted `skogai/.dotfiles` with `--replace-history --take-remote-all --only
   dotfiles` and `MISE_AGE_KEY_FILE=~/.config/fnox/age.txt`: 68 files.
5. Repos and plugins, history watcher, tools. mise can't read gh's token from
   the keyring: without `MISE_GITHUB_TOKEN` it hits GitHub's rate limit.

Backup, with the old nvim config: `~/.local/state/mise/backups/pre-adopt-2026-12-25/`.

Open: `npm:@tobilu/qmd` not installed, mise's trust check stops on its
dependency `stdout-update@4.1.2` (published by hand, 4.1.1 came from CI).
`~/.local/bin/mise` and the `skogai-health` timer are missing.

## the laptop

Checked 2026-12-12 with `--check --on skogix-laptop omarchy laptop`: the same 4
new files, nothing else changes. All done: `/etc/mise` last written 2026-12-25
10:27, on the shared `main` since the same morning (`mise/layout.md`). Order was:

1. `~/.config/skogai/mise/homes/install omarchy laptop`
2. `~/.config/mise/miserc.local.toml` has to name every part, its `env` hides
   the machine's: `["laptop", "omarchy"]` there now
3. `mise dot sync`, `mise dot pull`. Its `config.toml` has one line the
   workstation's lacks (`PLANNOTATOR_SHARE_URL`): keep it.

dot, amy, goose and codex stay without a login (skogix skipped it, 2026-12-14).
When wanted: `mise/homes/install omarchy workstation agents`, then `new`.
Their shells are in `config.agents.toml`, so a plain install leaves them alone.
aldervall's home needs nothing: the base works there, the rest is their own.

## open

- Desktop files, user services, secrets, agents' own keys.
