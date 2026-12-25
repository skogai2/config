---
permalink: config/mise/layout
type: plan
---

# mise layout: one shared base, one file per environment

Status: **in progress on the laptop, 2026-11-30** (see "rebuild on the
laptop" below). The workstation is untouched. Started because "sync everything 1-to-1" broke down: Omarchy
refreshes overwrote shared files, plaintext tokens rode along into the
shared history, and an invalid entry from the workstation (`"~/Games" = {}`)
paused all sharing (15 conflicts, 2026-11-29..30).

## the layout

| file | holds | shared? |
|---|---|---|
| `~/.config/mise/config.toml` | what every environment gets: tools, settings, shared `[dotfiles]` | yes, tracked |
| `~/.config/mise/config.<env>.toml` | what only that environment gets: tools, `[bootstrap]` parts, `[dotfiles]` entries | yes, tracked (every machine can read every env's file; only its own is loaded) |
| `~/.config/mise/miserc.local.toml` | `env = ["<env>"]`: which environment this machine is | no, never tracked |
| `~/.config/mise/config.local.toml` | origin connection, sync mode, one-off overrides | no, never tracked |
| `~/.config/mise/*.secret.env` | secret values, 0600, loaded by `_.file` until fnox | no, never tracked |

Environments: `laptop`, `workstation`, later `container`, `remote`.
Several can stack (`env = ["workstation", "gpu"]`); `env_sets` in a
shared `miserc.toml` can name a group.

## three kinds of tracked file

- **shared**: the same on every machine. Declared in `config.toml`.
- **only here**: one environment tracks it at all (sunshine and the
  quadlet units on the workstation). Declared in `config.<env>.toml`.
- **same path, different content**: every machine has the file but its
  own version (`hypr/monitors.lua`). Declared once in `config.toml` with
  `variants = [{ profile = "laptop" }, { profile = "workstation" }]`,
  or `[{ machine = true }]` when it's tied to the hardware, not the role.

Anything not declared is not tracked. Generated files (completions,
lockfiles, caches) and tools no longer used are left out on purpose, and
`coverage.md` says why.

## verified (2026-11-30, mise 2026.11.14)

- A `[dotfiles]` entry in `config.<env>.toml` is only declared when that
  env is active: with `-E laptoptest` `mise dot paths` showed it
  (`declared_in=config.laptoptest.toml`); without, it didn't exist.
- `config.local.toml` and `*.secret.env` are excluded by `[history]
  exclude`.
- `history.sync` can be overridden per machine in `config.local.toml`
  (`[settings.history] sync = "manual"`): the laptop is manual since
  2026-11-30.
- `miserc.local.toml` is excluded from history: the manifest's exclude
  list has `~/.config/mise/*.local.toml` (2026-12-04, checked by the
  pattern, not by trying to track the file).

## not verified yet

- What a pull does with a file whose entry only exists in another
  machine's `config.<env>.toml`.
- `profile` variants selected through `miserc.local.toml` (the docs only
  show `-E`).

## rebuild on the laptop

The laptop can afford to break, so it gets rebuilt from an empty
`[dotfiles]` instead of reshuffling 149 entries. Files on disk stay where
they are; only what's declared and its history start over.

1. Done 2026-11-30: fresh store (skogix). Watcher stopped, origin
   disconnected (`mise dot origin --remove`), old store moved to
   `~/.local/state/mise/history.old-2026-11-30` (3080 checkpoints, still
   holds the plaintext tokens: never publish it; delete once the new
   history is trusted). The 149 old entries are in
   `layout-old-entries.toml` here (reference, never loaded); `config.toml`
   has no `[dotfiles]` and `conf.d/dotfiles-tracking.toml` is gone (copy
   in the old store dir). `[history] exclude` now has
   `~/.config/mise/*.local.toml` and `*.secret.env` patterns.
2. Done 2026-11-30: `miserc.local.toml` (`env = ["laptop"]`) and an empty
   `config.laptop.toml`; `mise config ls` loads it without `-E`.
3. Declare groups one at a time, each with its reason, in this order:
   shell, git and core tools, agents, desktop, apps. Every entry goes
   through `mise dot track --dry-run` first (secrets check, file count).
4. When the laptop is right, it becomes the base the workstation adopts
   (its own pass, with skogix, not from the laptop).

Workstation backup before any of that touches it (2026-12-04):
`~/.local/state/mise/backups/workstation-2026-12-04.bundle` (0600, 98M), a
`git bundle --all` of the whole history store up to checkpoint 3210
(3035 checkpoints, 501 files). Holds plaintext secrets: never commit or
push it. Restore with `git clone <bundle> <dir>`. Not in it: the unsaved
edits to `herdr-app/keys.json` and `omarchy/shell.json`.

Origins (2026-12-04): the end goal is the empty private
`skogai/.dotfiles`. The old `skogai2/.dotfiles` holds leaked secrets and
gets archived once both machines are on the new one. The workstation was
disconnected from it (`mise dot origin --remove`); its watcher still
saves locally. The laptop connects to the new one with `mise dot origin
set`, which pushes every checkpoint saved before connecting, so its
history gets searched for secrets first.

Workstation joined (2026-12-04 05:26): old store at
`~/.local/state/mise/history.old-2026-12-04` (plus `config.toml.pre-join`
and the old `conf.d/dotfiles-tracking.toml`; holds plaintext secrets, never
publish). `mise dot origin set` refuses an unrelated history (connecting
saves a first checkpoint), so the join was
`mise bootstrap --adopt https://github.com/skogai/.dotfiles --replace-history --take-remote-all --only dotfiles --yes`
after a `--dry-run`: 30 files written, no other bootstrap part ran. Sync
is `manual` in `config.local.toml`, the watcher unit is stopped (still
enabled: it starts again at boot, saving locally only). `config.workstation.toml`
is tracked from the shared `[dotfiles]`. `STEAM_SKOGAI_API_KEY` and the
`git-tokens.secret.env` file moved into the default profile of
`fnox/config.toml` (both decrypt; encrypted to the laptop key only, so
`fnox reencrypt` adds the master). `~/.ssh/skogix-age.txt` is the live
master key again (re-created by skogix, 600). Bare `false` in mise
`[env]` unsets a variable, so the hook settings are the string `"false"`.

Join notes from before it ran: the laptop publishes to
`skogai/.dotfiles` (27 checkpoints, history scanned: no plaintext
secrets). Draft `config.workstation.toml` in `.skogai/tmp/ws-join/`
(gitignored): mbx cargo wrapper, `OLLAMA_*`, `SKOGAI_AGENT`, the master age
key and gce ssh key in `[settings.age]`, empty `[dotfiles]`. Decided by
skogix: auto stage/commit hooks off on the workstation (shared has them
on); no `FNOX_PROFILE`, fnox runs on its default profile. Left out:
`BW_SESSION` (plaintext session key, never carried over).
Before relying on the default profile: the workstation's
`fnox/fnox.toml` keeps `STEAM_SKOGAI_API_KEY` and the
`git-tokens.secret.env` file under `[profiles.skogix]`, and the new repo
dropped `fnox.toml` for `fnox/config.toml`, so move those two into the
default `[secrets]`/`[files]` of `fnox/config.toml` during the join.
Remaining steps: old store aside, `miserc.local.toml`, copy the draft,
connect, pull.

Done 2026-12-04, first real save: the laptop is connected to
`https://github.com/skogai/.dotfiles.git` on branch **`main`**, sync
`manual` (`[history.origin]` in `config.local.toml`). The repo wasn't
empty: `master` has one `init` commit with a README (unrelated history,
which mise won't push over), so the history lives on `main` and `master`
stays as it is. `origin set --branch main` refuses a branch that doesn't
exist yet, so `main` was pushed once with plain git first (after a
secrets scan of every commit), then connected (`29 identical, 0
differing`). After that, `mise dot sync` publishes. Checked from a fresh
bare clone: 19 checkpoints, the two encrypted files are
`mise-encrypted-file-v1`, the demo value appears nowhere in plaintext.
The workstation adopts with `--branch main`.

`~/.config/mise/config.toml` and `config.laptop.toml` are tracked
(checkpoint 19; `fnox scan` and a value check found no secrets): they're
the setup itself (`[dotfiles]`, recipients, `[bootstrap]`), so a new
machine needs them. mise stores the global config at `config/<file>` in
the history, not under `home/`. Left for the file-by-file pass:
`files/` and `config/files/` (two copies of `cloudflared.service`),
`.skogai/config/mise.toml`.

Cleanup 2026-12-04: `~/.config/mise` holds only `config.toml`,
`config.laptop.toml`, `config.local.toml`, `miserc.local.toml`,
`git-tokens.secret.env`; `conf.d/` (empty), `files/` and `config/files/`
(two copies of `cloudflared.service`, unreferenced) and
`.skogai/config/mise.toml` (not loaded) moved to
`~/.local/state/mise/cleanup-2026-12-04/`. `[history] exclude` cut from
48 patterns to 5, one per thing that needs it (checkpoint 21, published
`faa4531`); the old `config.toml` is in the same cleanup dir.

`~/.config/fnox/config.toml` tracked **plain** (checkpoint 26,
2026-12-04): it holds the age provider (public recipients) and secrets
as age ciphertext only, safe to publish by fnox's design; encrypting it
again would hide only the secret names and make its diffs unreadable.
skogix cut fnox down the same day to this one file with one secret
(`SKOGIX_TEST_SECRET`, default profile); `fnox.toml`, `~/.config/fnox.toml`,
`~/fnox.toml`, the profiles and `FNOX_PROFILE` are gone, and so is the
`fnox/fnox.toml` entry. A shell started before that still has
`FNOX_PROFILE=skogix` and fails with `Profile 'skogix' not found`: open
a new one.

The master key `~/.ssh/skogix-age.txt` is backed up in skogix's password
manager (2026-12-04): a new machine needs it, then `mise bootstrap
--adopt`.

Laptop history checked before it becomes the base (2026-12-04): 6
checkpoints (the shell baseline 2026-11-30 21:14, then five `zsh/.zshrc`
edits up to 2026-12-01 01:26), 17 entries / 21 files, one branch,
`git fsck --full` clean, working tree equal to checkpoint 6, no origin.
Every file in every checkpoint was grepped for tokens, keys, passwords
and long literal exports: no secrets (the hits were `credstore inject` in
`.bashrc`, atuin's stock comments and the `*.secret.env` excludes). No
recipients, so it isn't encrypted. The manifest's exclude list still has
~45 patterns from the old setup that match nothing tracked now.

## declared so far (laptop rebuild)

### 1. shell: shared, `config.toml` (2026-11-30, checkpoint 1)

Every machine and container gets a shell, so all of it is shared.

| entry | why |
|---|---|
| `~/.zshenv`, `~/.config/zsh` | zsh (ZDOTDIR); the whole folder, completions and `.zshrc.bck` included (skogix, 2026-12-04) |
| `~/.bashrc`, `~/.bash_profile`, `~/.bash_logout`, `~/.profile` | bash and login shells |
| `~/.config/fish/{config.fish,conf.d,functions}` | fish |
| `~/.inputrc`, `~/.editorconfig`, `~/.XCompose` | readline, editors, compose keys |
| `~/.config/atuin/config.toml` | shell history config; only this file (skogix, 2026-12-04) |

Left out on purpose: `zsh/.zsh_history` (shell history: 86 lines matched
secret patterns on 2026-12-04; global `[history] exclude`),
`zsh/.zcompdump` (generated, excluded), `fish/completions/*.fish`
(generated), `fish/fish_variables` (fish rewrites it),
`atuin/permissions.ai.toml`, `starship.toml` (not needed, skogix
2026-12-04; dropped at checkpoint 8, earlier versions stay in history).

### 2. secrets: shared, `config.toml` (2026-12-04, checkpoint 11)

| entry | why |
|---|---|
| `~/.config/fnox/fnox.toml` (`encrypt = true`) | fnox secrets; values are fnox ciphertext already, the history copy is encrypted again by mise |

`[history.encryption] recipients` held the path
`"~/.config/fnox/fnox.toml"` (a file path where a public key goes); now
the master `age10233kmd5…4zyj` (`~/.ssh/skogix-age.txt`) and the laptop
key `age100lv8…dx50` (`~/.config/fnox/age.txt`), see
`../secrets/fnox.md`. The workstation key goes in before it needs to
read anything.

Adding a recipient re-encrypts only the latest version of each file
(the watcher did it on its own at checkpoint 17; `mise dot save
--re-encrypt` then had nothing left to do). Checked by decrypting every
saved version with the master alone: checkpoints 11-16 open only with
the laptop key, 17 opens with either.

Not tracked: the private key (`fnox/age.txt`, `~/.ssh/age.txt`), and
`fnox/config.toml` (in `[history] exclude`).

How a stored encrypted file looks, and how it was checked: the blob is a
`mise-encrypted-file-v1` header, then an age payload; decrypted, that's
zstd; decompressed, a short path/mode header followed by the file. The
last `<file size>` bytes matched the live file with `cmp`. `mise dot
history diff` reports encrypted files as `changed` even when they aren't
(it doesn't decrypt).

Demo, `~/.config/fnox/myexamplesecret.txt` (throwaway value
`not-a-real-secret-v1`/`-v2`, 0600, `encrypt = true`), 2026-12-04:

1. `mise dot track --encrypt` saved it as checkpoint 12.
2. No object anywhere in the history repo contains the value in plaintext.
3. Editing it to v2: the watcher saved checkpoint 13 by itself, still
   encrypted.
4. `mise dot rollback --to 12 -y <file>` wrote v1 back (mise decrypts
   on restore) and kept the 0600 mode.
5. With the identity settings pointed at nothing
   (`MISE_AGE_IDENTITY_FILES='[]' MISE_AGE_KEY_FILE=/nonexistent`) the
   same rollback exits 1, `cannot unlock …: No matching keys found`, and
   leaves the file alone. mise also tried `~/.ssh/id_rsa`
   (`age.ssh_identity_files`) and skipped it: it has a passphrase.

Rerun step 2: `git --git-dir=$HOME/.local/state/mise/history/repo.git
rev-list --all --objects | cut -d' ' -f1 | git
--git-dir=$HOME/.local/state/mise/history/repo.git cat-file --batch |
grep -a -c not-a-real-secret` prints `0`.

### found on the way

- `[bootstrap.services.mise-history]` (the watcher) was removed from
  `config.toml` on 2026-11-23 17:57, with 150 other lines (old checkpoint
  `c9d42948`); the unit file stayed, so the watcher kept running. Not
  re-added: ask skogix whether that edit was deliberate.
- `bin/health` fails `coverage` and `dot-*` until the rebuild is done:
  expected.

## decisions and findings (2026-12-25)

**#5, decided by skogix: env files only.** `config.toml` plus
`config.<env>.toml`; no `conf.d/` topic fragments.

**#4, joined on the workstation, laptop left: why the branches won't merge.**

- mise's design is one branch that every machine shares. Differences go in
  `config.<env>.toml` or `variants`, not in a branch per machine
  (`dotfiles/sync.md`, `dotfiles/history.md#variants` in the mise docs).
- `main` (302 commits) and `workstation` (81) in `skogai/.dotfiles` have no
  common ancestor. mise refuses to combine such histories, by design, so no
  `sync` or `pull` flag fixes it.
- `workstation` starts 2026-12-14 16:15 with "initial checkpoint (75
  files)", nine minutes after the old store was moved aside for a re-adopt:
  a new local history began instead of continuing `main`'s.
- `main` has had no commit since 2026-12-14 14:02, before the split, so
  nothing published there is newer than `workstation`. The laptop may still
  hold unpublished edits (offline 2026-12-25, not checked).
- **The published `workstation` branch is also invalid** (testbox,
  2026-12-25): its last publish, 2026-12-18, has three `mode = "copy"` entries
  (`zsh/CLAUDE.md`, `zsh/completions`, `zsh/gen-completions`) with no source
  under `~/.dotfiles`. One bad entry puts all 69 files in conflict, and
  `--take-remote-all` can't get past it. The live config has dropped them,
  but that isn't published yet. Publish before anything adopts this branch.
- Published 2026-12-25 05:49 (`79e2b3e`): the branch is valid again.
- **Done 2026-12-25 06:10:** joined as `fd328d2` on `main` (no force push);
  the workstation is connected to `main`, 0 differing, `health` passes. The
  `workstation` branch is no longer used. Backup:
  `~/.local/state/mise/backups/workstation-2026-12-25-pre-join.bundle`.
- **Laptop switched 2026-12-25** over hc, after skogix's answers (below).
  Reviewed first: Two shared files lean on `/etc` files from the workstation:
  `zsh/.zshrc` (mise is activated in `/etc/zsh/zshrc`, which the laptop
  lacks) and `git/config` (`/etc/gitconfig`). Settle those first.
- The plan was: add one commit on `main` with both tips as parents and the
  workstation's current files, then connect both machines to `main`. No
  history is rewritten.
  - Rehearsed 2026-12-25 with two throwaway homes and a local origin, without
    the two encrypted files. The workstation switched with
    `mise dot origin set <url> --branch main --sync manual`, 0 differing. The
    home on old `main` got one conflict (`zsh/.zshrc`), kept its unpublished
    edits, and edits then travelled both ways.
  - Not covered: the two encrypted files.
- Laptop checked over hc 2026-12-25 (mise 2026.12.7, connected to no origin,
  22 entries). History up to `513914e` is backed up on the workstation in
  `~/.local/state/mise/backups/laptop-2026-12-25.bundle`.
  - It can't publish: its history has encrypted and plaintext versions of
    `atuin/config.toml` (commit `8c8a921`). So: back up its live files, then
    re-adopt the joined `main` with `--replace-history`.
  - `config.laptop.toml` on both shared branches holds `[history.origin]`,
    which mise rejects as machine-local when `env = ["laptop"]`. Remove it in
    the join. A clean home with the laptop env then applied everything.
  - Laptop-only settings to carry into `config.laptop.toml`: `CONTAINER_HOST`
    and `DOCKER_HOST` (they point at the workstation's podman), plus its few
    extra tools, packages and aliases.
  - 30 of the files the workstation tracks differ on the laptop and 3 are
    missing there, so the re-adopt needs a choice per file.

**#7, researched, proposed: `track` as the rule, `fnox` as the only
exception.** `variants` already covers per-machine content, and `symlink`,
`copy` and `template` would overwrite the live file on apply; the invalid `copy` entries above are
the second time a non-track entry blocked everything (first: 2026-12-11). `mode = "fnox"`
(fnox >= 1.44) keeps a file that holds secrets out of the dotfiles repo.
Candidates are the two `encrypt = true` files, `aichat/config.yaml` and
`omarchy/shell.json`, which today stop a fresh adopt when the age key is
missing. Catch: edits made in the live file must go back with
`fnox set --file`, or the next apply overwrites them. `dot-modes` in `health`
would need to allow `fnox`.

**Shared files prepared for the laptop (2026-12-25, skogix's answers).**

- Bar plugins on both machines: `config.omarchy.toml` (now tracked); laptop
  needs `env = ["laptop", "omarchy"]` in `miserc.local.toml`. Laptop-only
  plugins, tools, packages and env are in `config.laptop.toml`.
- `zsh/.zshrc` starts mise itself when `/etc/zsh/zshrc` hasn't, and
  `git/config` no longer needs `/etc/gitconfig`.
- Per machine: `hypr/looknfeel.lua`, `zed/settings.json`,
  `opencode/opencode.json`. Untracked: `spotifast`. Everything else: the
  workstation's version, `herdr-app` included.
- fnox: the workstation's `config.toml` already held every laptop secret with
  the same values, encrypted to both machines. The Context7 key moved in from
  `fnox.toml`, which is now in `~/.local/state/mise/cleanup-2026-12-25/`.
- Rehearsed with the laptop's real files and history-free adopt: 64 files
  written, no conflicts, the per-machine files kept.

**What the laptop switch taught (2026-12-25).**

- Backups on the laptop: `~/.local/state/mise/backups/pre-join-2026-12-25/`
  (`files.tgz`, `history.tgz`).
- `--take-remote-all` refuses to replace a file it can't save first ("history
  does not save it"). Back up, write the shared version in place, run again.
  Skip encrypted and other-machine files when you do: writing
  `omarchy/shell.json` from the repo put age ciphertext in the live file and
  the laptop's bar fell back to defaults until it was restored.
- An entry in `config.<env>.toml` still reaches every machine through the
  shared manifest (this answers "not verified yet" above). Only
  `variants = [{ profile = "<env>" }]` keeps it to one environment, and
  `mise dot track --profile` also adds a `default` variant: remove that.
- `omarchy/shell.json` is `track-local` now: it holds a Termix key, `encrypt`
  can't be combined with variants, and each machine has its own bar.
- A pull deletes files that left the shared repo. Dry-run first.
- A tracked symlink is shared as a link (`glow.yml` was one; now a file).
