---
permalink: config/mise/testbox
type: reference
---

# testbox: try bootstrap and adopt in a throwaway container

`bin/testbox` builds an Arch container (`mise/testbox/Containerfile`),
copies the setup repo into it read-only, and runs
`mise bootstrap --adopt` there as `skogix`. Nothing touches this machine.
It is the standing test environment from PROJECT.md §1: try a
bootstrap or dotfiles change here before running it on a real machine.

## run it

```sh
bin/testbox                        # adopt skogai/.dotfiles main, every part but the Omarchy task
bin/testbox --fast                 # also skip tools (the ~90 [tools] are the slow part)
bin/testbox --env workstation      # with config.workstation.toml active
bin/testbox --take-remote          # origin wins over /etc/skel's .bashrc and .bash_profile
bin/testbox --origin ~/src/dotfiles --ref my-branch   # a branch before it's pushed
bin/testbox --shell                # open a shell in the box afterwards (it stays)
bin/testbox -- --verbose           # anything after -- goes to mise bootstrap
```

`bin/testbox --help` lists every option. The full output, plus
`mise dot status`, `mise bootstrap status` and a listing of `~` afterwards,
goes to `.skogai/logs/testbox-<time>.log`. The exit status is the
bootstrap's.

## what's in the box

- Arch (`archlinux:latest`) with git, sudo and base-devel. Nothing else from
  our config: bootstrap has to bring zsh, fish, podman and the rest.
- systemd as PID 1, so `services`, `linux-systemd-units` and
  `systemctl --user` behave like on a booted machine. `skogix` has linger on.
- `skogix`, uid 1000, in `wheel`, passwordless sudo, home `/home/skogix`
  (the config hardcodes that path).
- mise in `~/.local/bin`, as on the real machines (#3). The version is the
  host's `mise --version` unless `--mise-version` says otherwise, checked
  against the release's `SHASUMS256.txt`.
- `MISE_SYSTEM_PACKAGES_ELEVATE_WITH=sudo`: without sudo, mise falls back to
  `run0`, which needs polkit.
- No credentials. The setup repo is cloned on the host with the host's git
  login, and the box only gets a read-only bare copy at `/origin.git`.
  `--age-key <file>` mounts an age identity read-only, for encrypted history
  entries. Without one they have to fail closed, which is a test in itself.

## defaults, and why

| default | why |
|---|---|
| `--skip task` | `[tasks.bootstrap]` runs `omarchy-setup-security-sshd` and `omarchy-install-service-tailscale`, which don't exist outside Omarchy. PROJECT.md §1 has "guard it so other machines can run bootstrap" open; once it's guarded, drop this default. |
| no `--take-remote-all` | a fresh machine pauses on `.bashrc` and `.bash_profile` from `/etc/skel`, so the box does too. Use `--take-remote` to get past it. |
| podman, else docker | podman runs systemd in a container with `--systemd=always`; docker needs `--privileged` and the host's cgroup tree. `TESTBOX_ENGINE` overrides. |

`TESTBOX_BUILD_ARGS` and `TESTBOX_RUN_ARGS` add flags to the engine's
`build` and `run`, for a proxy or `--network host`. `--base <image>
--no-sync` builds on an image that already has git and sudo, for a network
with no Arch mirror.

## gotchas

- **A shallow origin can't be adopted.** git rejects the fetch ("shallow
  roots are not allowed to be updated") and mise only says `couldn't find
  remote ref refs/remotes/origin/setup`. `bin/testbox` refuses a shallow
  `--origin` up front. Fix: `git fetch --unshallow` in that checkout.
- **The read-only copy needs `safe.directory`.** It's owned by the host user,
  not `skogix`, and git refuses it with the same mise error. The
  Containerfile sets it system-wide for `/origin.git`.
- **Recent systemd won't boot on a cgroup v1 host.** The container just
  exits. Arch with podman is cgroup v2 and fine. Elsewhere `--no-systemd`
  runs `sleep infinity` as PID 1; services and systemd units can't be
  checked then.

## first runs (2026-12-04)

Run in a cloud sandbox with docker, `--no-systemd`, no Arch mirror (so
`--skip task,packages`) and no GitHub API (so `--fast`). Packages, tools,
services and systemd units are still untested. They need a run on a real
machine with podman.

1. Without `--take-remote`: the adopt pauses on 2 conflicts, `~/.bashrc` and
   `~/.bash_profile` (from `/etc/skel`). Nothing is written or
   bootstrapped. This confirms the guess in `adopt.md`'s open list.
2. With `--take-remote`: all 33 tracked files are written, `dotfiles` is a
   no-op, bootstrap exits 0.
3. Found: `mise_shell_activate = { zsh = true }` wrote its block into
   `~/.zshrc` and `~/.zprofile`. But `~/.zshenv` sets
   `ZDOTDIR=~/.config/zsh`, so zsh never reads those two files. Activation
   still works because `~/.config/zsh/.zshrc` runs `mise activate zsh`
   itself. Not checked: whether mise picks `$ZDOTDIR` when bootstrap runs
   from a zsh that has it set (the box ran it from bash, as a fresh
   machine would). Either drop `mise_shell_activate` or make it land in
   `$ZDOTDIR`. To decide, together with the double activation in #13.
