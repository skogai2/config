---
permalink: config/mise/bootstrap
type: reference
---

# mise bootstrap: declarative machine state

Ansible-style desired state in `~/.config/mise/config.toml`
(`[bootstrap.*]`). Each declared entry is converged (`present`/`absent`)
and re-applying is a no-op; anything not declared is left alone. Hooks and
the `bootstrap` task run on every apply, so they must be safe to repeat.

## state (2026-10-31)

`mise bootstrap plan`: 12 unchanged, 0 to do (2026-11-11). Declared:

| part | declared |
|---|---|
| accounts | group `skogai` (system); skogix and aldervall in it (`groups = ["skogai", "wheel"]`, fish) |
| packages | `pacman:` podman, podman-docker, podman-compose, fish, zsh present; docker-compose, docker-buildx, ufw-docker absent; mise-owned tools absent (mise over pacman, 2026-11-20) |
| services | `mise-history` (built-in `history-watch`, user), in skogix's `config.toml` again since 2026-12-12 |
| repos | shared: `~/.config/skogai`, `~/.config/nvim`, `~/skogai`, `~/Work`, `~/codex`, two Omarchy themes; workstation: `~/.config/containers/systemd`; omarchy env: 11 bar plugins (moved there 2026-12-25, laptop-only ones in `config.laptop.toml`) (2026-12-12). A checkout with uncommitted work shows as `unknown`, and stops `apply` unless `--skip-dirty` |
| shell | `mise_shell_activate = { fish = true }` |
| tools | `[tools]`, run by `mise install` |
| task | `[tasks.bootstrap]`: Omarchy's sshd/Tailscale flows, guarded |

Removed from the config on 2026-10-31 (skogix's call, after the
2026-10-29 rewrite left them as comments): the cloudflared unit/dir/token
files, the `/skogai` dirs and `coord.db`, the agent users claude, dot, amy
and goose, and `user.login_shell`. The machine still has all of them;
they're just not declared. Their notes below say how they were declared,
for when they come back.

## run order

accounts/plugins → files/packages → services/firewall/compose →
repos/dotfiles → shell → systemd units/user → tools → task/final hook.
The `dotfiles` step is a no-op for track entries; history is written by
`--adopt` or the watcher, never by bootstrap (`adopt.md`).

## commands

- `status` (= `ls`), `plan`: read state / preview changes
- `packages` (`apply`, `status`, `use`, `upgrade`, `prune`, `import`,
  `export`, `brew tap/untap`, `where`)
- `services` (`apply`, `status`, `remove`)
- `linux systemd-units` (`apply`, `status`)
- `firewall`, `compose`, `repos` (`apply`, `status`, `update`, `exec`),
  `files`, `accounts`, `user`, `mise-shell-activate`, `plugins`: each has
  `apply`, `status`
- `secrets status`: see `secrets.md`
- `remote`: bootstrap machines over SSH
- `unapply`: remove what a config environment/module created

Read-only (`status`, `plan`, `--dry-run`) runs freely. `apply` and
anything else that writes is confirmed first.

## parts

### packages: adopt, divergences only (2026-10-14)

Omarchy owns the base package set (Omarchy 4 marks its stock packages
explicit and doesn't keep its install list on disk, so `pacman -Qqe` can't
tell the two apart). `[bootstrap.packages]` declares only packages skogix
actively chooses or rejects.

- Don't declare a package `absent` if an installed package `provides` it.
  `"pacman:docker" = { state = "absent" }` resolved to `podman-docker`,
  and the dry run would have removed it. The `podman-docker` ↔ `docker`
  conflict already keeps Docker out.
- On pacman/AUR, `"latest"` only means installed (no version pins);
  upgrades stay with `pacman -Syu`. `prune`/`import` are Homebrew-only.
  `aur:` is a built-in manager like `pacman:`.
  `aur:oh-my-zsh-git` declared 2026-11-23 for zsh (`../shell/zsh.md`).
- Open: go through `pacman -Qqe` for the other choices (bitwarden,
  tailscale, the AUR packages).

#### mise over pacman (skogix, 2026-11-11; done 2026-11-20)

When mise manages a tool, the pacman copy goes, unless something needs
it. (mise itself is the exception: pacman's `mise-bin` stays for root and
other accounts, `SKOGAI.md` own mise first.) Removed and declared `absent`: `herdr`, `podlet`,
`termix-bin`, `fzf`, `lazygit`, `ripgrep`, `starship`, `zoxide`.
`atuin` was already gone. The session PATH puts mise's shims and
installs before `/usr/bin` (`systemctl --user show-environment`), so
Omarchy's scripts get mise's copies in the session; root, TTY logins
without mise, and system units don't see them at all.

Kept, with the reason:

| package | why |
|---|---|
| `cloudflared` | the root system unit and its update unit run `/usr/bin/cloudflared` |
| `python` | kitty, uwsm, ufw, libreoffice and ~40 more depend on it |
| `nodejs-lts-jod` | bitwarden-cli, yt-dlp |
| `lua` | hyprland, wireplumber |
| `jq`, `gum` | required by `omarchy` |
| `podman` | podman-compose, podman-docker; declared present |
| `ruby`, `rubygems` | tobi-try |
| `dotnet-host` | dotnet-runtime |
| `luarocks` | mise's comes from `lua` in `~/Work` only; nvim needs one everywhere |

Not pacman, same rule: Claude Code comes from mise only (skogix,
2026-11-21). It's declared `latest` by Omarchy's
`/etc/mise/conf.d/omarchy-tools.toml`, not by us. The native installer's
copy (`~/.local/bin/claude` → `~/.local/share/claude/versions/`, 1 GB,
2.1.325 while mise had 2.1.330) was removed. Gotcha: `installMethod` in
`~/.claude.json` still says `native`; update with `mise up claude`,
not `claude update`.

To find new duplicates: for each name in `~/.local/share/mise/shims`,
`pacman -Qqo /usr/bin/<name>`, then `pacman -Qi` for `Required By`.

### services (2026-10-14)

System mode only starts/stops/enables/masks units a package or managed
file already provides. User mode (`scope = "user"`) writes a plain
`dev.mise.<name>.service` from `command`, plus the built-ins
`history-watch` and `tool-update`. Units with hardening or an
`EnvironmentFile` belong in `systemd-units`.

- `cloudflared`: commented out in the config (seen 2026-11-11); the
  service still runs. Its unit at
  `/etc/systemd/system/cloudflared.service` is hand-placed (no owning
  package); a copy sits in `~/.config/mise/files/cloudflared.service`.
- `mise-history`: declared (unit `dev.mise.mise-history`).
- `sshd`, `tailscaled`: left to Omarchy. Its menu flows also add the UFW
  rule, keys, sshd hardening, `tailscale up`, operator, bar plugin. The
  bootstrap task calls those flows instead.
- `docker.socket`: can't be declared; a missing unit is `unknown` and
  fails the apply.
- `collie` (herdr plugin), `voxtype` (Omarchy's `voxtype setup systemd`),
  `omarchy-tailscale-receive` (enabled 2026-10-14): owned elsewhere.
- Podman: socket enabled, service disabled (`../containers/podman.md` step 9).

### firewall: nothing declared (2026-10-14)

UFW, and every rule and default on it is Omarchy's (deny in, LocalSend
53317, `limit 22/tcp`). mise only removes rules it created (comment
`mise:<name>`); `exclusive = true` runs `ufw reset` and would wipe
Omarchy's rules. It needs root even for `status`. Adopt it for rules
skogix adds, e.g. quadlet ports (rootless Podman publishes through UFW's
input chain).

### compose: not adopted (2026-10-14)

Needs Docker Compose v2 (`--project-directory`, `config --hash`);
podman-compose supports neither. Containers live in the quadlet repo
(`~/.config/containers/systemd`), managed by hand in that repo.

### files (2026-10-14; removed 2026-10-31)

`[bootstrap.files]`/`[bootstrap.directories]` converge content, owner,
group and mode, with sudo only where needed. No `source`/`content` =
permissions only, never created or removed. `notify` reloads a declared
system service after `daemon-reload`, so unit files can live here.

How it was declared, for when it comes back:
- cloudflared: the unit (`source = "./files/cloudflared.service"`, root
  0644, `notify = ["cloudflared"]`), `/etc/cloudflared` (root 0755), the
  token as permissions-only (root 0600).
- `/skogai` and `coordination/` (2775), `bin/` and `tools/` (2755),
  `coord.db` (permissions-only, 0664), all `skogix:skogai`. mise checks
  only declared paths; deeper drift needs `chgrp -R skogai /skogai` and
  `find /skogai -type d -exec chmod g+s {} +` again.

### accounts (2026-10-14; agents removed 2026-10-31)

`[bootstrap.groups]`/`[bootstrap.users]` run first, so files can name
them as owners. Only set fields are managed; `groups` adds memberships
without removing others unless `exclusive_groups = true`. mise counts the
primary group as membership. Apply needs sudo, status doesn't.

- Declared: group `skogai`, users skogix and aldervall (2026-12-01;
  password set by hand with `passwd`, Omarchy first login does the rest).
- Removed: claude (`/usr/bin/bash` since the 2026-10-14 ssh tests), dot,
  amy, goose (`nologin`); all system users, primary group `skogai`,
  `/home/<name>`, IDs not pinned. They exist on the machine.
- `nologin` blocks login, `ssh`, `su`, `sudo -i`; `sudo -u <agent> <cmd>`,
  systemd `User=` and cron still work.
- **End goal: real login shells for agents** (`ssh
  claude@skogix-workstation`). Touches `shell`, per-agent
  `authorized_keys`, sshd config and Omarchy's `limit 22/tcp` rule. Not
  designed yet.

### repos (2026-10-14; two off 2026-10-31)

`[bootstrap.repos."<path>"]` = `url` (+ optional `ref`). Missing
checkouts are cloned; without `ref`, existing ones stay put; `repos
update` fast-forwards. mise never deletes a checkout or touches local
work: a dirty checkout or a mismatched origin fails apply
(`--skip-dirty` skips instead).

- Declared: `~/.config/skogai`, `~/.config/containers/systemd`, and
  (2026-11-11) `~/skogai`, `~/skogix`, `~/Work`.
- Commented out until they're set up again: `~/.skogai` (dot-skogai; not
  a git checkout any more) and `/skogai` (dash-skogai; its origin is
  `skogai2/skogix` now).
- Submodules: only with `submodules = true` on the entry (default
  false). A mismatched origin fails the step with no override; ssh and
  https forms of the same url count as a match (source, `adopt.md` §3).

### shell (2026-10-14)

- `mise_shell_activate`: `fish = true`, so `config.fish` has the managed
  `mise:activate` block. `~/.config/fish/conf.d/00_mise_activate.fish` is
  still there too, so fish activates mise twice. Open: delete the conf.d
  file.
- `user.login_shell`: removed 2026-10-31; skogix's shell stays declared
  on the user (`shell = "/usr/bin/fish"`).
- zsh: installed, not set up (`~/.zshrc` is a uv stub). Needs `zsh = true`
  here and `atuin init zsh`.

### systemd-units (2026-10-14)

`[bootstrap.linux.systemd.units.<name>]` writes
`~/.config/systemd/user/dev.mise.<name>.{service,timer}`, then enables and
restarts it. mise only touches `dev.mise.*`. No mise activation inside:
absolute paths, set `PATH`. Secrets go in `environment_file`.

- None declared. `dev.mise.gptme-server.service` is still on disk and
  active, an orphan from the 2026-10-14 migration: `dev.mise.*` is
  excluded from history, so a fresh machine doesn't get it. Open: declare
  it again or stop and delete it.

### tools

Step 16 is `mise install` for `[tools]`; see `SKOGAI.md` for the layers.

### task and hooks (2026-10-14)

`[tasks.bootstrap]` runs after everything else, with `[tools]` on PATH:
`systemctl is-enabled -q sshd.service || omarchy-setup-security-sshd`,
same for `tailscaled`, and (2026-11-09) the `skogai-health` timer linked
from `../machine/units/` when `systemctl --user is-enabled` says it isn't.
A no-op on this machine. It assumes Omarchy, so it
fails elsewhere (open: guard it). No hooks declared (`pre-/post-packages`,
`-repos`, `-dotfiles`, `-user`, `-tools`, `final`).

### remote, unapply, plugins: not now (2026-10-14)

- `remote` sends a project dir, not the global config, so using it means
  moving the bootstrap config into a repo first. It was used once to adopt
  `skogai2/claude-home` as claude's mise config (`../secrets/fnox.md`).
- `unapply <env>` only targets config environments/modules
  (`mise.<env>.toml`); everything here is global.
- `plugins` add package prefixes for other programs' state (VS Code, `gh`
  extensions, Helm); none here.

## open

- Full fresh-machine run in a container or VM (packages, accounts, repos,
  submodules, tools).
- Guard `[tasks.bootstrap]` for machines without Omarchy.
- `[history] git_email = "mise@{hostname}"`, so machine and agent commits
  can be told apart.
