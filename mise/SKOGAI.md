---
permalink: config/mise/skogai
type: router
---

# mise

mise (https://mise.jdx.dev) is the base of skogai config: tool versions,
machine state (`bootstrap`) and dotfile history. skogai builds on it and
replaces none of it.

<routes>

- bootstrap.md - declared machine state: what's declared, per-part decisions, gotchas
- layout.md - plan: shared `config.toml` + `config.<env>.toml` per environment (laptop, workstation, ...), laptop rebuilt from an empty `[dotfiles]`
- homes/README.md - many homes on one machine (people and agents): machine and base in `/etc`, each person in their own `~/.config`, repos on top; accepted, not installed yet; `homes/try` proves it in a container
- dotfiles.md - `~/.config` tracked in place: rules, excludes, watcher, history of fixes
- testbox.md - throwaway Arch container for trying `mise bootstrap --adopt` before a real machine (`../bin/testbox`): options, what's in it, first results
- adopt.md - how `mise dot` history becomes a bootstrapped machine (`--adopt`, step order, what gets saved, watcher timing), read from the mise source
- dotfiles-upstream.md - read before changing a dotfile through the origin repo. Never commit secrets there.
- old-dotfiles.md - the old rcm repo (`~/.local/src/old-skogai/dotfiles`): inventory against the live machine, no decisions
- coverage.md - every `~/.config` entry tracked or decided; checked by ../bin/check-coverage
- coverage-triage.md - checklist of the undecided entries, in batches with proposals, to go through with skogix
- dotfiles-prune.md - checklist of borderline tracked dotfiles to review (keep vs bloat, 2026-11-20 audit)
- health - `mise-binary`, `doctor`, `bootstrap-plan`, `dot-capture`, `dot-sync`, `dot-modes`, `dot-unsaved`, `dot-links`, `coverage`. All checks: ../bin/health
- lock.md - lockfiles: no global one (why `mise lock --global` fails on Omarchy), project ones committed
- secrets.md - how secret values reach mise (`[bootstrap.secrets]`, fnox); keys are in ../secrets/fnox.md

</routes>

## rules

- Read-only commands (`status`, `plan`, `diff`, `ls`, `--dry-run`,
  `--help`) run freely. Anything that writes is confirmed first;
  `mcp__skogai-mise__list_commands` classifies each command.
- Never read `mise env` or `mise://env` into a conversation without
  asking.
- Use mise's own commands on the dotfile history, never raw git or
  systemctl on its store.
- Every `mise dot` write goes through the lead, one at a time; other
  agents return a verdict plus the exact command (2026-10-30).
- `mise doctor` exits 1 when it has problems, and its output includes
  env and settings: parse only the `N problem(s) found:` block, never
  print the rest.
- Don't save `~/.config/mise/config.toml` with `mise edit` (2026-11-23).
  Its editor (`crates/mise-interactive-config`) nests one level only:
  values inside inline tables are saved as strings (`allow_builds =
  "[a, b]"`, `"{ state = absent }"`, which bootstrap reads as `unknown`)
  and `[a.b]` sub-tables collapse into inline tables. Edit by hand or with
  `mise settings set`, then check `mise bootstrap plan` shows `0 unknown`.

## config layers (2026-10-31)

| file | holds |
|---|---|
| `~/.config/mise/config.toml` | `[tools]` (48), `[env]`, `[settings]`, `[dotfiles]`, `[history]`, `[bootstrap.*]`, `[tasks.bootstrap]`, `wrappers.cargo` (runs `mbx`, from the `mr-boxington` tool) |
| `~/.config/mise/config.local.toml` | `[history.origin]`; untracked |
| `~/.config/mise/ollama.secret.env` | one secret, 0600; untracked |
| `~/.config/mise/files/` | sources for `[bootstrap.files]` (`cloudflared.service`) |
| `/etc/mise/conf.d/omarchy.toml` | Omarchy: `upgrade.auto_prune = false`, `cursor-agent` tool alias |
| `/etc/mise/conf.d/omarchy-tools.toml` | Omarchy: the agent CLIs (claude, codex, opencode, ...) plus gh, node, uv |
| `/etc/mise/conf.d/omarchy-agent-accounts.toml` | Omarchy: `wrappers` for claude/codex/grok through `omarchy-agent-account-exec` |

The global config and `files/` are versioned by the dotfile history; the
`/etc` layers belong to Omarchy.

`[env]` sets, by name: `DO_NOT_TRACK`, `LOADOUT`, `EDITOR`, `VISUAL`,
`PAGER`, `TMPDIR`, `FM_HOME`, `WORKTRUNK_VERBOSE`,
`CLAUDE_CODE_PLUGIN_STORE_DIR`, `CLAUDE_CODE_ENABLE_FUNCTION_HOOKS`,
`SKOGAI_CONFIG_DIR`, `SKOGAI_DOCS_DIR`, `SKOGAI_CLAUDE_CODE_DOCS`,
`SKOGAI_CLAUDE_CODE_DOCS_DIR`. atuin dotfiles vars also set env vars and
aliases (`../shell/atuin.md`); who owns what is walkthrough item 3.

## own mise first (2026-12-14)

Decided (skogix, 2026-12-14): skogix runs mise's own build in
`~/.local/bin/mise`, updated with `mise self-update`. Pacman's `mise-bin`
stays installed for root (`homes/install`) and the accounts that have no
mise of their own, so it is still declared in
`homes/machine/config.omarchy.toml`. `mise-binary` in `health` checks that
the own one comes first on PATH and that every shim, command wrapper and
`dev.mise.*` unit names it. `/etc/profile.d/skogai.sh` and `/etc/zsh/zshrc`
(`homes/machine/files/`) put it first. A `reshim` run by the other copy
points the shims back at that copy: run `~/.local/bin/mise reshim`.

## one binary: pacman's mise-bin (2026-12-06, #3, superseded 2026-12-14)

Decided (skogix, 2026-12-06): mise comes from pacman, as long as PATH is
managed. `mise-bin` from Omarchy's `omarchy` repo (2026.12.3, built a day
after the release; self-update disabled), declared in
`config.workstation.toml` because that repo exists only on Omarchy
machines. `~/.local/bin/mise` is deleted. The shared `config.toml` has no
`"pacman:mise"` absent entry any more: `mise-bin` provides `mise`, so
the entry would uninstall it (the docker trap, `bootstrap.md`).
Update with `pacman -Syu`, never `mise self-update`.

Why the 2026-11-11 decision flipped: pacman's copy no longer lags
(`extra/mise` was 3 days behind, `omarchy/mise-bin` 1 day), Omarchy lists
`mise-bin` in its base packages, and `omarchy-fish`/`omarchy-zsh` require
`mise`. Two copies split by context: the desktop PATH has `~/.local/bin`
before `/usr/bin`, Omarchy's SSH PATH has it after.

"PATH is managed" means `mise-binary` in `health` passes: one `mise` on
PATH, owned by a package, and every shim, command wrapper and
`dev.mise.*` unit names it. After the switch: `mise reshim` repointed the
shims, the `cargo` wrapper was relinked by hand, and the watcher unit's
`ExecStart` edited by hand, because the watcher isn't declared in
bootstrap any more (`layout.md`, found on the way). Not yet: the laptop
(same steps), and `bin/testbox` still installs mise to `~/.local/bin`
(plain Arch has no omarchy repo; `extra/mise` would do there).

## two binaries (2026-11-20, superseded 2026-12-06)

`~/.local/bin/mise` (current, the shims point at it) and pacman's
`/usr/bin/mise` (2026.10.17, self-update disabled). Decided: the
`~/.local/bin` one wins (skogix, 2026-11-11). Pacman's was removed
2026-11-20 and is declared `absent` (`bootstrap.md`, mise over pacman).

- mise's command wrappers (`~/.local/share/mise/command-wrappers/bin/`:
  `claude`, `codex`, `grok` from Omarchy's `[wrappers.*]`, `cargo` from
  ours) are symlinks to the mise binary that created them. Made on
  2026-11-07 by `/usr/bin/mise`, so starting `claude` ran the old mise,
  which warns `unsupported lockfile version 4` in `~/Work`. `mise
  reshim` doesn't touch them; repointed by hand with `ln -sfn
  ~/.local/bin/mise <name>` (2026-11-20). Check them after any mise
  reinstall.

## MCP server

`skogai-mise` runs `mise mcp`.
- Tools: `list_commands` (catalog with `read`/`write`/`destructive`
  labels, can't run anything), `install_tool`, `run_task` (runs arbitrary
  task code).
- Resources: `mise://tools`, `mise://tasks`, `mise://env`,
  `mise://config`.
- Everything else (`ls`, `outdated`, `doctor`, `--help`) goes through
  Bash.

## upgrade to 2026.12.2 (2026-12-04, issue #2)

`mise self-update` from 2026.11.14. Before and after were the same:
`bootstrap plan` 17 unchanged / 0 unknown, the `cargo` command wrapper
still points at `~/.local/bin/mise`, `bin/health` has the same failures
(none from mise). Nothing used `ubi:`. `~/Work/mise.lock` stays at
`lockfile_version = 4` and still reads (`mise install --dry-run`: all
installed). New lockfiles are rev 5, older mise can't read them, and
`mise lock --upgrade` converts.

What changed and touches our pages (release notes v2026.11.15..12.2):
- Trust: a mise command typed on a terminal now trusts the project config
  (one-time notice, with an undo command). Activation, shims, scripts and
  paranoid mode don't. `trusted_config_paths` ignores relative entries.
  `mise use -g` no longer marks `~` as trusted. `mise trust --worktrees`
  covers every worktree of a repo. -> #10 (paranoid).
- The command-wrapper dir now comes first on PATH for `mise x`, tasks,
  `mise env` and shims. Wrapped commands keep the shims on PATH.
- Dotfiles: the watcher folds autosaves within 5 min into one checkpoint;
  `mise dot track` writes to `write_targets.dotfiles`; dirs with a
  `CACHEDIR.TAG` are skipped; `[history] git_name` takes `{hostname}`
  (`bootstrap.md` open item).
- Bootstrap: `[bootstrap.settings.git]` (global git config keys, not
  experimental), `[bootstrap.ssh]` (`authorized_keys`, `~/.ssh/config`),
  `[bootstrap.tools.<account>]` (tools for another user, e.g. agents),
  `mise bootstrap status --last-applied`, pull mode, rolling remotes.
- age: `AGE-PLUGIN-…` identities (TPM, YubiKey, Secure Enclave) decrypt
  `[env]` values. Nothing about post-quantum keys. -> #8.
- `ubi:` removed; `npm:` tools pinned by full SHA-256.

## check (2026-10-31)

- (2026-12-04: now 2026.12.2, see the upgrade section above.)
- mise 2026.10.17; 2026.10.23 available. After `mise self-update`, run
  `mise bootstrap plan` (the watcher unit drifts on upgrades).
- `mise bootstrap plan`: 13 unchanged, 0 to do. `repos status`: both
  declared repos `current`. 2026-11-11: 12 unchanged (cloudflared
  service commented out); 5 repos declared, all `current`. `mise dot
  status`: 84 entries, 342 files, checkpoint 1406. mise 2026.11.5.
- `mise dot status`: 54 entries, 174 files, up to date, published.
  2026-11-05: 176 files (checkpoint 950), after excluding
  `spotifast/milkdrop/**`; `bootstrap plan` still 13 unchanged.
- `mise doctor`: one problem, `claude` (aqua:anthropics/claude-code)
  missing from Omarchy's tools layer.

## walkthrough

A guided walk through mise's features across sessions: adopt, ignore, or
adopt in place of something else. Markers: `[ ]` not started, `[~]` in
progress, `[x]` decided, `[-]` skipped. At the start of a session, take
the `[~]` item (else the first `[ ]`), run `mise <command> --help`, go
through it with skogix, and record the outcome in the item's page.

The notes cite `tmp/mise-docs/...`, a clone of mise's docs that lived in
this repo's gitignored `tmp/`. It's gone; re-clone to follow them.

- [x] 1. `bootstrap`: `bootstrap.md`
- [~] 2. `dotfiles`: `dotfiles.md`, `dotfiles-upstream.md`
- [ ] 3. aliases and env vars: `shell-alias` (`ls`, `get`, `set`,
  `unset`), `set`/`unset` (`[env]`), `env`, `vars` (`ls`, `prompt`,
  `unset`), `tool-alias`. Question: does mise replace atuin's vars and
  aliases, complement them (per-project `[env]` vs global), or stay out?
- [~] 4. secrets: `secrets.md`
- [ ] 5. extras: `tasks`/`run`/`watch`, `daemons` (pitchfork; a
  `pitchfork.service` user unit exists), `oci`, `deps` (`[deps] npm`
  is set), `skills`, `generate`, maintenance (`lock`: decided,
  `lock.md`; `outdated`, `upgrade`, `prune`, `doctor`).

## open

- fish activates mise twice (`bootstrap.md` shell).
- `dev.mise.gptme-server` is an undeclared orphan (`bootstrap.md`
  systemd-units).
- `~/.skogai` and `/skogai` come back into `[bootstrap.repos]` once
  they're set up again.
- History rewrite for leaked files (`dotfiles.md`, history of fixes).
