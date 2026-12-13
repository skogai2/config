---
permalink: config/mise/secrets
type: reference
---

# mise secrets: how secret values reach mise

The mise side of secrets. Keys, recipients and who can read what are in
`../secrets/fnox.md` (fnox + age). Status (2026-12-04): no mise `[env]` holds a
secret; real secrets sit in `~/.config/fnox/config.toml` (age), none rotated
yet. The default path and the agent-shell question are proposed below
(#12 accepted 2026-12-14, #11 waiting on skogix).

## commands

- `mise secrets ls` (experimental): secret names from the project's source
- `mise bootstrap secrets status`: whether declared secret inputs are
  present
- `fnox` (a mise tool): jdx's secret manager, which mise integrates with

## two separate mechanisms (tested 2026-10-14)

- **`[bootstrap.secrets]`** names inputs (`name = "ENV_VAR"`) that
  `[bootstrap.files]` (`template = true`) and `[dotfiles]` templates read
  with `secret()`. Works from the global config and doesn't care where the
  values come from.
  - `fnox exec -- mise bootstrap files apply` wrote a 0600 file. A rerun
    is `unchanged`; after a rotated value (`fnox set`) the plan shows
    `update`.
  - Without values, `plan` marks the file `unknown` ("required secret
    unavailable") and apply/dry-run stop before writing anything.
    `secrets status --missing` exits 1. A `-v` apply log didn't contain
    the value.
- **`[secrets.fnox]` + task `secrets = [...]`**: per-task grants. Only a
  project `mise.toml` is read (the global config is ignored), and tasks
  started by `mise bootstrap` can't receive secrets. The who-and-mode
  example works on 2026.10.9: claude can't get `skogix-only`, the human
  can, `mise env` shows nothing.

## gotchas

- A task with an identity that can't decrypt runs anyway, with empty
  values and exit 0. Fix: `if_missing = "error"` at the top of
  `fnox.toml`; then the task fails (rc 1).
- `fnox set` on an age provider stores ciphertext. The global fnox config
  `~/.config/fnox/config.toml` loads from any directory (currently
  `default_provider = "keychain"` plus one example secret).
- Never read `mise env` or `mise://env` into a conversation without
  asking.

## where real secrets are (2026-12-04)

Checked against the full `skogai/.dotfiles` history (`main`, 58 checkpoints):

- **No mise `[env]` loads a secret.** `391dbc0` (05:58) dropped the
  `_.file = "~/.config/mise/git-tokens.secret.env"` loader from the shared
  `config.toml`; `config.laptop.toml` and `config.workstation.toml` load none.
  The ollama `_.file` line is still commented out.
- **fnox** (`~/.config/fnox/config.toml`, tracked plain, ciphertext only):
  `[secrets]` `STEAM_SKOGAI_API_KEY`, `OLLAMA_API_KEY`, `LITELLM_MASTER_KEY`,
  `SKOGIX_TEST_SECRET` (age) and `BITWARDEN_TEST_SECRET` (rbw); `[files]`
  `~/.config/mise/git-tokens.secret.env` (age). No `env =` or
  `if_missing =` set, so both are fnox's defaults (`true`, `"warn"`).
- **No shell runs `fnox activate`** (fish's line is commented out), so no fnox
  secret reaches a shell or an agent on its own today.
- **Nothing reads the git tokens.** In every checkpoint, `SKOGAI_GIT_TOKEN`
  and `SKOGAI_CLAUDE_GIT_TOKEN` appear only in that removed loader. git
  uses `gh auth git-credential` for github.com only; no `fj` or
  `forgejo-mcp` config names them. The quadlet/Forgejo repo
  (`~/.config/containers/systemd`) isn't in the dotfiles and wasn't checked.
- **Still plaintext on disk:** a `[files]` entry is written by
  `fnox files write` as a 0600 file and stays there; `fnox remove --file`
  drops only the declaration. `ollama.secret.env` wasn't in the laptop's
  `~/.config/mise` after the cleanup (`layout.md`); the workstation may
  still have one.
  `[history] exclude` keeps `*.secret.env` out of the dotfiles history.
  `secrets/health` `plaintext-env` fails while any `~/.config/mise/*.secret.env`
  exists.
- **Leaked, not rotated:** both git tokens (dotfiles origin since
  2026-11-28 10:09) and `STEAM_SKOGAI_API_KEY` (2026-11-30 09:15). Moving a
  value doesn't un-leak it.

Still outside fnox: the cloudflared token (`/etc/cloudflared/token`, root
0600, hand-placed), gptme's `~/.config/gptme/server.env`, and the API
tokens cleared out of atuin vars on 2026-09-30 (`../shell/atuin.md`).

## default path for real secrets (#12, accepted 2026-12-14)

skogix: "Everything in fnox, given only to the command that needs it".
Set in `~/.config/fnox/config.toml` the same day; name what a command gets:
`fnox exec --only SPOTIFY_CLIENT_ID -- <cmd>` (plain `fnox exec --` hands over
all of them). The plain files from `~/.ssh` are copied in and compared
(`../secrets/fnox.md`). What was agreed:

1. **`fnox exec --` wrappers are the default** (a task's
   `run = "fnox exec -- <cmd>"`, or `fnox exec -- <cmd>` by hand). fnox's
   own mise guide recommends them and calls `mise-env-fnox` an experiment;
   `[secrets.fnox]` stays project-only and experimental, and tasks started
   by `mise bootstrap` can't receive secrets that way. Revisit when it's
   stable.
2. **Top of `~/.config/fnox/config.toml`: `env = "exec"` and
   `if_missing = "error"`.** `"exec"` keeps every secret out of any future
   `fnox activate` shell (and so out of agent sessions) while `fnox exec`
   still injects it. A secret that should be in the shell opts in with
   `env = true`. fnox says `"exec"` is not an access boundary: anything that
   can run `fnox get` with a key can still read it. Separation between
   users stays the age keys' file permissions (`../secrets/fnox.md`).
   `if_missing = "error"` is already a rule in `fnox.md`, just not set.
3. **No `[files]` entries for env-style secrets.** They become plaintext
   files that outlive the command. A value a command needs in its env goes
   in `[secrets]`; a tool that only reads a file gets `as_file = true`
   (a temp 0600 file that `fnox exec` deletes afterwards).
4. **One secret at a time, rotate the leaked ones**, verify with
   `fnox get <NAME> | wc -c` (not `fnox check`).

## the git tokens: revoke, don't move

Nothing reads them, so the move is a revoke. Steps, on the machines:

1. In Forgejo (`https://git.skogai.se`, user settings → Applications),
   delete the token behind `SKOGAI_GIT_TOKEN` (skogix) and, as an admin or
   as `claude`, the one behind `SKOGAI_CLAUDE_GIT_TOKEN`. First check the
   quadlet repo and any `fj`/`forgejo-mcp` setup outside the dotfiles; only
   make a new token for a real reader, then store it with
   `fnox set <NAME>` (age) and hand it over with `fnox exec --`.
2. On the laptop: `fnox remove --file ~/.config/mise/git-tokens.secret.env`,
   then `rm ~/.config/mise/git-tokens.secret.env` (remove leaves the file).
3. The same `rm` on the workstation, after its next `mise dot pull`.
4. `bin/health` on each machine: `plaintext-env` passes once no
   `*.secret.env` is left (a workstation `ollama.secret.env` goes the same
   way: its users move to `fnox exec` with `OLLAMA_API_KEY`).
5. Steam: revoke and re-issue `STEAM_SKOGAI_API_KEY` at
   `https://steamcommunity.com/dev/apikey`, `fnox set STEAM_SKOGAI_API_KEY`,
   check with `fnox get STEAM_SKOGAI_API_KEY | wc -c`.
6. History: the leaked values are in the old store
   (`skogai2/.dotfiles` and the `history.old-*` backups), not in
   `skogai/.dotfiles` (scanned). Once both are revoked the values are dead,
   so archiving `skogai2/.dotfiles` is enough; the `git-filter-repo`
   rewrite in `dotfiles.md` only matters for values that stay valid.

## proposed: agent shells and mise env (#11)

Waiting on skogix. The blocker is gone: global `[env]` holds no secrets
(above). Proposal: add the Claude Code `SessionStart` hook that writes
`mise hook-env` into `$CLAUDE_ENV_FILE`, so agent shells match fish and
the `mise exec --` gotcha in `AGENTS.md` goes away. Guards that keep it
safe: secrets stay in fnox with `env = "exec"` (proposal above), and
`secrets/health` `plaintext-env` fails if a `*.secret.env` file comes back.
A secret put straight into `[env]` (as with `mise set -g` on 2026-11-30)
still isn't caught; never use `mise set` for a secret.

## open

- Not tested: a root-owned target (cloudflared) through mise's sudo
  helper, and `--prompt-secrets` (needs a TTY).
- Provider: age recommended over keychain, since keychain needs an
  unlocked desktop session.
- Interactive-shell secrets: `fnox exec` per command or `fnox activate`.
