# Containers: Docker → Podman

This is a living record of the container-runtime setup, updated directly as
the agreement changes — not derived from any single dotfiles file. It
documents a deliberate divergence from Omarchy's stock Docker setup, the same
way `../desktop/window-manager.md` tracks divergence from Omarchy's default bindings.

## Why

Omarchy ships a full Docker environment by default: `docker`,
`docker-buildx`, `docker-compose`, `lazydocker`, `ufw-docker`, a `docker.socket`
enabled at boot, Docker-specific UFW rules, a `Super+Shift+D` TUI binding, a
Docker.desktop launcher, and menu entries — plus an opt-in (never used on this
machine) "Sudoless Docker" toggle that adds the user to the root-equivalent
`docker` group. Emil decided to move off Docker entirely in favor of Podman
(rootless by default, no always-on root daemon) rather than keep tuned the
sudoless-vs-sudo Docker tradeoff.

## What changes

- **Packages:** remove `docker`, `docker-compose`, `docker-buildx`,
  `ufw-docker`. Install `podman`, `podman-docker` (provides/conflicts with
  `docker` — this is what lets the `docker` command keep working, backed by
  Podman), `podman-compose`.
- **`lazydocker` stays installed.** It has no hard dependency on the `docker`
  package. It talks to the Docker Engine API at `$DOCKER_HOST`, which
  `podman-docker` points at the rootless Podman socket (see the systemd
  bullet), so it keeps working as long as `podman.socket` is enabled.
- **No changes needed to:** `~/.config/hypr` (`Super+Shift+D` binding),
  Docker.desktop launcher, Omarchy menu entries, or the `d=docker` atuin
  alias — all of them call `docker`, which keeps working.
- **systemd:** disable/stop `docker.socket`. Podman doesn't need an
  always-on root daemon. The `podman` CLI itself (`podman ps`, quadlets,
  `podman-compose`) is daemonless and reads container state directly, with
  no socket involved. Docker-API clients are different: lazydocker, Docker
  SDKs, and anything that mounts `docker.sock`. `podman-docker` ships
  `/etc/profile.d/podman-docker.sh`, which exports `DOCKER_HOST` to the
  rootless socket (`$XDG_RUNTIME_DIR/podman/podman.sock`) for non-root
  users. So keep **`podman.socket` (user-level) enabled**. It starts
  `podman.service` on demand; don't enable the service itself (step 9).
- **Firewall:** remove the Docker-specific UFW rules (`allow-docker-dns`
  entries for `172.17.0.1:53`) and the `ufw-docker` iptables hook in
  `/etc/ufw/after.rules`. Podman's rootless networking (pasta) doesn't route
  through a host bridge the way Docker's does, so these rules become dead
  weight, not a safety net.
- **Compose files:** two live stacks exist outside this repo —
  `~/tmp/docker-compose.yml` (termix + guacd; confirmed disposable, no data
  migration needed) and `~/claude/projects/gptme/docker-compose.yml`
  (gptme-server + computer-use). `docker compose` itself resolves to
  `podman-compose` as an "external compose provider" (podman's own
  mechanism), so the compose files and their documented `docker compose ...`
  commands work unchanged — no need to type `podman-compose` explicitly.

## Status

Executed 2026-10-07. What actually happened, in order:

1. `sudo systemctl disable --now docker.socket`.
2. `sudo pacman -S podman podman-docker podman-compose` — pacman detected the
   `podman-docker` ↔ `docker` conflict itself and removed `docker` as part of
   the same transaction (confirmed at the prompt, not a separate step).
3. `sudo pacman -Rns docker-compose docker-buildx ufw-docker`.
4. Also installed `podlet` (not originally planned) — generates systemd
   Quadlet units from a podman command/compose file/existing object, for
   later use if any of these stacks should move from compose to proper
   user-level systemd units.
5. Verified `docker version` reports "Podman Engine", and `docker compose
   version` invokes podman-compose via podman's external-provider
   mechanism (prints a one-time notice, silenced per step 6).
6. `atuin dotfiles var set PODMAN_COMPOSE_WARNING_LOGS false` — silences
   that "Executing external compose provider" notice on every invocation.
7. Firewall: removed the two `allow-docker-dns` UFW rules (`172.17.0.1:53`,
   for `172.16.0.0/12` and `192.168.0.0/16`) via `sudo ufw delete`. Found
   that `ufw-docker`'s package removal left its iptables hook orphaned in
   `/etc/ufw/after.rules` (package removal doesn't revert hand-injected file
   edits made by `ufw-docker install`) — a `# BEGIN UFW AND DOCKER` /
   `# END UFW AND DOCKER` block referencing the now-nonexistent `docker0`
   interface and `DOCKER-USER` chain. Backed up to
   `/etc/ufw/after.rules.bak-docker-removal` and stripped with `sed`, then
   `sudo ufw reload`.
8. Confirmed `lazydocker`, the `Super+Shift+D` Hyprland binding,
   Docker.desktop, and the Omarchy menu entries needed no changes — they all
   call `docker`, which is now Podman.

9. (2026-10-14) Found that the user unit `podman.service` (Podman API) had
   been enabled directly on install day, Oct 7 (its preset is `enabled`).
   At every login it pulled in `podman.socket`, then failed with
   `unexpected fd received from systemd: cannot listen on it`. Fixed by
   disabling the service and enabling **only the socket**
   (`systemctl --user disable podman.service`,
   `systemctl --user enable --now podman.socket`). Socket activation
   verified: a `_ping` on `/run/user/1000/podman/podman.sock` returned
   `OK`, with the service starting on demand. (An earlier version of this
   page said nothing needed the API. That was wrong: `DOCKER_HOST` points
   at this socket, see the systemd bullet above.)

Confirmed clean: `grep -n "ufw-docker\|DOCKER-USER" /etc/ufw/after.rules`
after the strip + `ufw reload` prints nothing.

Outstanding: final confirmation that the gptme stack
(`~/claude/projects/gptme`) comes up cleanly under `docker compose up`. The
`~/tmp` stack (termix + guacd) no longer exists. As of 2026-10-14 both run
as quadlets (`termix.service`, `termix-guacd.service`).

## hosts: the quadlet stack is workstation-only (skogix, 2026-11-20)

Don't clone `skogai/podman` (`~/.config/containers/systemd`) to other
hosts for now. Other machines join skognet as termix hosts
(`termix/hosts-config/hosts.yaml` in that repo, served from
`termix.skogai.se` on the workstation), not by running the stack.

- The `[bootstrap.repos]` entry moved out of the shared
  `~/.config/mise/config.toml` into the workstation's untracked
  `config.local.toml` (bootstrap reads repos from it, tested
  2026-11-20). **Open:** add it there on the workstation:
  `[bootstrap.repos."~/.config/containers/systemd"]`, `url =
  "https://github.com/skogai/podman.git"`.
- `containers/health` prints `ok ... no quadlet stack on this host` when
  the checkout is absent.
- skogix-laptop still had a checkout (cloned before this decision). Its
  units are generated from it, so they start at every boot until the
  checkout is gone: stop them, then move the checkout aside (it holds the
  untracked `.env` files; don't delete it unread).
- Why not a second connector on tunnel `skognet-cloudflare`: ingress
  rules live in Cloudflare and apply to every connector, and Cloudflare
  spreads requests across connectors without checking the origin. A
  connector without termix/mcphub behind it returns 502 for its share of
  requests; one with its own copies serves different data.

## gotchas (2026-11-20, seen on skogix-laptop)

- A changed `.network` file doesn't change an existing network: podman
  keeps the subnet it created (here `10.89.2.0/24` from 2026-11-07, while
  the file pinned `10.89.7.0/24`), and `<name>-network.service` succeeds
  because the name exists. A container asking for a fixed `ip=` then
  fails `requested static ip ... not in any subnet` (exit 126) until the
  network is removed and recreated with its containers stopped.
- `systemctl --user link` alone doesn't start a timer at boot: the
  `pg-backup` and `quadlet-health` timers were `linked`, never `enabled`,
  so nothing ran after a reboot and `quadlet-health` failed on missing
  dumps. The repo's install steps (`enable --now`) are the fix.

## remote connections (skogix-laptop, 2026-12-17)

The laptop runs no stack; it drives other hosts' podman over SSH with
`podman system connection` (stored in
`~/.config/containers/podman-connections.json`). `podman-remote` 6.2.1
comes from mise (`podman = "latest"`).

| name | URI | auth |
|---|---|---|
| `workstation` (default) | `ssh://skogix@skogix-workstation/run/user/1000/podman/podman.sock` | `~/.ssh/id_ed25519` |
| `skogix-1080-skogix` | `ssh://skogix@10.10.0.47/run/user/1000/podman/podman.sock` | ssh-agent (RSA key) |
| `skogix-1080-aldervall` | `ssh://aldervall@10.10.0.47/run/user/1001/podman/podman.sock` | ssh-agent (RSA key) |

Use: `podman-remote ps` (default connection) or
`podman --connection <name> ps`. Plain `podman` stays local. Test all:
`for c in $(podman system connection list --format '{{.Name}}'); do podman --connection $c info --format "$c {{.Host.Hostname}} running={{.Store.ContainerStore.Running}}"; done`

Each remote user needs `systemctl --user enable --now podman.socket`.
The laptop's own socket was found disabled on 2026-12-16 (step 9 above had
been done on the workstation) and was enabled then; lazydocker needs it.

Gotchas:
- Podman's Go SSH client (also with `--ssh native`) rejects the whole
  `~/.ssh/known_hosts` if any line has key type `ssh-mldsa44-ed25519`
  (`unknown key algorithm`). Those lines were removed; OpenSSH may add
  them again on a later connect to such a host.
- `--identity` pointing at a passphrase-protected key fails with
  `bcrypt_pbkdf: empty password`; podman can't prompt. Leave identity
  empty and podman uses `$SSH_AUTH_SOCK`.
- 10.10.0.47 only accepts the agent's RSA key, not `id_ed25519`, so the
  `skogix-1080-*` connections fail when the agent is empty. Adding
  `id_ed25519.pub` to both users' `authorized_keys` there would remove
  that dependency.

## Later: the quadlet stack

`~/.config/containers/systemd/` is its own git repo (`skogai/podman` on
GitHub) and the real home of the running containers. It holds Podman
Quadlet units per stack: agentbot, agentchattr, basic-memory, mcphub,
pangolin, paperclipai, skogai-tunnel, skognet-dns and termix. Alongside
those are helper units in `units/` (`pg-backup`, `quadlet-health` and their
timers), scripts in `bin/`, docs in `docs/` (e.g. `docs/networking.md`), and
its own `SKOGAI.md`, `PLAN.md` and `SECRETS.md`. This page only covers the
Docker → Podman runtime switch. It does not cover that stack.

A big chapter for a later session: walk through that repo the way
`../desktop/window-manager.md` walks the Hyprland bindings. Record what each stack is,
whether it's still wanted, and how it relates to the compose files above.
The repo is managed by hand in the repo itself. mise's `[bootstrap.compose]`
and `systemd-units` don't take it over (decided 2026-10-14, see `../mise/bootstrap.md`).
