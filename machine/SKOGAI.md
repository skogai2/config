---
permalink: config/machine/skogai
type: router
---

# machine

Machine-wide state that no other concern owns. Declared machine state
(packages, users, services) is mise's: see ../mise/bootstrap.md.

<routes>

- health - `failed-units`: systemd user units that failed or keep restarting. Run all checks with ../bin/health
- units/skogai-health.timer - runs ../bin/health daily at midnight local time; `skogai-health-notify` sends a critical desktop notification when it fails

</routes>

## health timer

`bin/health` fills missing user-session environment variables from the
current user's existing `/run/user/<uid>` directory and bus socket. This
lets agent shells inspect user services; explicit environment values
are preserved. A sandbox must still permit access to the user bus.

The same pattern as `quadlet-health`. Installed 2026-11-09, and declared:
`[tasks.bootstrap]` in `~/.config/mise/config.toml` links the three
units from this checkout and enables the timer when it isn't enabled yet
(../mise/bootstrap.md, task and hooks). By hand, the same thing:

```sh
systemctl --user link ~/.config/skogai/machine/units/skogai-health.service \
  ~/.config/skogai/machine/units/skogai-health-notify.service \
  ~/.config/skogai/machine/units/skogai-health.timer
systemctl --user enable --now skogai-health.timer
```

The service's PATH starts with `~/.local/bin`: `/usr/bin/mise` (pacman
`mise-bin`) is a different version from the shell's `~/.local/bin/mise`,
and checking the wrong one fails `doctor` and `bootstrap-plan`. The
units are linked by a `[tasks.bootstrap]` line rather than declared in
`[bootstrap.linux.systemd.units]`, because mise's units have no
`OnFailure=`. A unit-file test or `systemd-analyze verify` doesn't catch
a PATH problem; a live run under the real unit (`systemd-run`) does.

## user units (workstation, 2026-12-12)

`~/.config/systemd/user` isn't tracked: nothing in it is only there.

| unit | comes from | on a new machine |
|---|---|---|
| `skogai-health` | this repo, `units/` | `[tasks.bootstrap]` |
| `pg-backup`, `romm-backup`, `backup-mirror`, `quadlet-health` | `skogai/podman`, `units/` | `[tasks.bootstrap]`, only where `SKOGAI_MACHINE` is `workstation` |
| `dev.mise.mise-history` | mise | `[bootstrap.services]` |
| `voxtype`, `pitchfork`, `antigravity-cli-daemon`, `plannotator-inbox`, `steer`, `steer-sync` | the tool's own setup | run that setup |
| `captains-deck-web`, `dev.mise.gptme-server` | leftovers: disabled, their program is gone | nothing |
| `collie`, `no-mistakes-daemon-*`, `t3code` | their tool; disabled | nothing |

## two copies of mise and atuin

pacman installs `/usr/bin/mise` (mise-bin) and `/usr/bin/atuin` beside
the user installs (`~/.local/bin/mise`, mise's atuin). Anything with its
own PATH (systemd units, MCP configs) can pick the other one: put
`~/.local/bin` first or name the binary. mise's copy always wins
(skogix, 2026-11-11). 2026-11-20: the pacman copies of mise, atuin,
herdr and other mise-owned tools are gone and declared `absent`
(`mise/bootstrap.md`, mise over pacman), so there's one copy of each.
`herdr-binary` stays as a guard against Omarchy bringing its herdr back.

Every failing check notifies once a day, so fix (or knowingly accept)
failures quickly. The timer doesn't repeat what notifies on its own
(2026-11-25): the unit sets `SKOGAI_HEALTH_SKIP=containers` (bin/health
prints `containers ok health: skipped`) and `FAILED_UNITS_IGNORE=
quadlet-health.service pg-backup.service` (shown as `ignored`, not a
failure). A run of `bin/health` by hand still checks both. `quadlet-health` runs
hourly but notifies only when its set of failing checks changes or
recovers (`bin/notify-on-change` in the podman repo, 2026-11-25): before
that, one stale backup gave a critical popup every hour (31 in a week).
