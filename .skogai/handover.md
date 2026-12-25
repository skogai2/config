# handover (2026-12-14)

## skogix-1080: third machine, set up 2026-12-25

Same layers as the laptop, own part `1080`. Steps, backup and what's open
(`qmd`, health timer): `mise/homes/README.md`, "skogix-1080".

## real config setup: base in /etc, people on top (mise/homes/README.md)

- Accepted by skogix, installed on the workstation 2026-12-12 with the
  `omarchy` and `workstation` parts. skogix's own mise, git and zsh files
  slimmed the same evening. Old ones:
  `~/.local/state/mise/backups/slim-2026-12-12/`.
- Desktop, terminals and tools versioned again (checkpoints 190-191, 64
  entries, 75 files): only files skogix made a choice in. Every other
  `~/.config` entry decided in `mise/coverage.md`. `omarchy/shell.json` is encrypted in history, it holds a
  Termix key.
- Laptop: skogix installed the base 2026-12-14 00:03. Next is steps 2-3 in
  `mise/homes/README.md`, "the laptop", through `hc exec --on skogix-laptop`.
  Tailscale last saw it 2026-12-13 09:23, so nothing is checked. The dotfiles
  origin was rewritten 2026-12-14 (`mise/dotfiles.md`): its old history won't
  fit, back up `~/.local/state/mise/history` before any pull.
- Secrets: skogix chose fnox, per command. The plain files in `~/.ssh` are
  copied and compared (`secrets/fnox.md`), and stay for now (skogix, 2026-12-14).
- Open for skogix: make a new Termix key (the old one is in plain text in
  `omarchy/shell.json`, and since 2026-11-14 in the history of the private
  `skogai2/.dotfiles`).
- Services done 2026-12-12: repos, bar plugins, history watcher and the
  backup timers declared in skogix's mise files; who owns which unit:
  `machine/SKOGAI.md`. `omarchy/shell.json` is tracked by the workstation
  only, the laptop has other bar plugins.
- Before the laptop pulls anything newer than checkpoint 188: compare the
  shared desktop files (hypr, terminals) with the laptop's own first.
- claude's home done 2026-12-14: the base's tools instead of its own six, own
  fnox file (`secrets/fnox.md`), and `hc exec --on claude-workstation ...`
  (added with `--via ssh -i ~/.ssh/claude-test claude@localhost`; that key only
  works from this machine). Two commits in `skogai2/claude-home` (public) not
  pushed: `8900b08`, `61fd83c`; skogix decides. Old config:
  `~claude/.local/state/mise/backups/base-2026-12-14`.
- The laptop waits: skogix skipped getting it online (2026-12-14). Don't ask
  again unless they bring it up.
- `/home/skogix` stays 0755; the sensitive files in it are closed
  (`secrets/fnox.md`, 2026-12-14).
- Two keys have been public: a Letta key (`skogai/skogcli`,
  `src/skogcli/data/default_settings.json`, since `3794bea`) and a Tailscale
  OAuth secret (`skogai/podman`, `compose.yaml`). skogix skipped replacing them
  2026-12-14: don't ask again.
- dot, amy, goose and codex: ready and tested (`mise/homes/README.md`), but
  skogix skipped it 2026-12-14: don't ask again. `config.agents.toml` keeps
  their logins out of a plain install.
  Talk goes through the Plannotator Inbox thread "Real config setup".

## step 1 of the mise layout rebuild: done (2026-12-04)

- Both machines sync dotfiles through the new private
  `skogai/.dotfiles` (clean history, scanned), manual sync, one shared
  `config.toml` plus `config.<env>.toml`, env picked by
  `miserc.local.toml`. Details and the exact join commands:
  `mise/layout.md`. Workstation at `5b6de2f`; the laptop needs a
  `mise dot pull` to get tonight's commits.
- fnox: default profile only, `fnox/config.toml`, re-encrypted to the
  master (`~/.ssh/skogix-age.txt`, re-created) and laptop keys.
- Backups (plaintext secrets, never publish):
  `~/.local/state/mise/backups/workstation-2026-12-04.bundle`,
  `~/.local/state/mise/history.old-2026-12-04`, laptop's
  `history.old-2026-11-30`.
- Next: rotate both git tokens and the Steam key; archive
  `skogai2/.dotfiles`; `.bashrc:50` bare `atuin init`; declare the
  remaining groups (git/core tools, agents, desktop, apps), then
  `coverage` and `dot-capture` in `bin/health` pass again.

## where we are

- `bin/health`: 19 checks across 7 groups, run hourly by the
  `skogai-health` timer (`machine/SKOGAI.md`). 2026-11-11: one real
  failure left, `failed-units: app-bitwarden@autostart.service`.
  2026-11-20: `herdr-binary` passes from every shell now.
- Coverage: every `~/.config` entry decided (`mise/coverage.md`;
  `ponytail` excluded for now, 2026-11-11).
- 2026-11-11: the vv-harness was retired (plugin no longer installed;
  F001-F007 all done). Its knowledge moved to the concern pages and
  `AGENTS.md`; `.harness/init.sh` is now `bin/test`; its hooks in
  `.claude/` are gone. `journal.md` is untracked.

## next

- Forgejo (`~/.config/containers/systemd/forgejo/README.md`, 2026-11-28): running, public at `git.skogai.se`, tailnet :8445 web and :2222 ssh, nightly `forgejo dump`. `skogai/podman` leaked publicly ~12:20-17:05 (fixed; check that the cf OAuth login from `1f8da86` is revoked). Open, for skogix: agents out of the Owners team, the two git tokens out of plaintext `~/.config/mise/config.toml` (fnox, then rotate `claude`'s), pin `forgejo-mcp`.
- mise `podman = "latest"` installs only the remote client (6.2.1), which shadows pacman's `/usr/bin/podman` (6.1.4): `podman unshare` fails. Decide which owns `podman` (`mise/bootstrap.md`).
- herdr-app (`agents/herdr-app.md`): mods and layouts inventoried with
  sources 2026-11-20; lazyvim reinstalled by hand 2026-11-21 after
  checkpoint 2327 deleted it (cause not found), now guarded by
  `herdr-app-layout` in `agents/health`. Open: agenttrail panel not back
  in the lazyvim layout; the panel's "Start Map here" button unexplained
  (Map runs via `mise run agenttrail:*` in `~/Work`).
- Test environment (container / test user) for bootstrap and adopt
  runs before touching this machine (PROJECT.md §1, `mise/adopt.md`).
- `app-bitwarden@autostart.service`: running again; its failures were
  crashes (SIGILL at logout, an OOM kill 2026-11-11 06:03), not config.
- Done 2026-11-20: mise over pacman. Pacman's mise, herdr, podlet,
  termix-bin, fzf, lazygit, ripgrep, starship, zoxide removed and
  declared `absent`; what's kept and why in `mise/bootstrap.md`.
- 2026-11-20: the quadlet stack is workstation-only
  (`containers/podman.md`, hosts). Open: on the laptop, stop its units and
  move `~/.config/containers/systemd` aside; on the workstation, add the
  repo to `config.local.toml`, check its network subnets and enable the
  `pg-backup`/`quadlet-health` timers (gotchas there).
- termix (`hosts.yaml`, skogai/podman `066892a`): every host declared,
  claude's share on `skogix-hosts`. Open: after the workstation pulls,
  copy host 4's docker setting to 1633, then delete hand-made hosts 1-4
  (needs `termix login`).
- 2026-11-20: lockfiles decided (`mise/lock.md`): no global one, project
  ones committed. skogai/monorepo#111 (python 3.14) open for merge.
- zsh: activate mise, so the agent tool shell matches fish (PROJECT.md §4).
- PROJECT.md §2: config outside `~/.config`, then packages.

## open for skogix

- 2026-11-30: `STEAM_SKOGAI_API_KEY` set in plaintext in
  `~/.config/mise/config.toml` (`mise set -g`, 07:15) and published to the
  dotfiles origin 09:15. Same fix as the git tokens below: move it to
  `git-tokens.secret.env` (or fnox), rotate the key at Steam, rewrite history.
- 2026-11-30: herdr-nvim's `bin/` launcher gone (mod rewritten 09:11), so
  rerun its installer with `lazyvim` on screen (`agents/herdr-app.md` step 2).
  The lazyvim losses were Herdr's escape hatch; layout restored.
- 2026-11-29: dotfiles publishing blocked since 11:01 (`dot-sync`):
  `SKOGAI_GIT_TOKEN` + `SKOGAI_CLAUDE_GIT_TOKEN` were plaintext in
  `mise/config.toml` and on the origin since 11-28 10:09. Now in
  `~/.config/mise/git-tokens.secret.env` (0600, untracked). Left: (1) rotate
  both in Forgejo and put the new values in that file; (2) pause the
  watcher on the workstation; (3) re-run `git-filter-repo --replace-text`
  on a mirror of the laptop store (tested: 0 hits, 2893 checkpoints kept),
  swap it in, `git push --force-with-lease` to origin; (4) re-adopt on the
  workstation (`mise bootstrap --adopt skogai2/.dotfiles --replace-history`).
  Steps per mise's encryption.html "remove plaintext from history".
- History rewrites for the leaked files (`mise/dotfiles.md`, open).
