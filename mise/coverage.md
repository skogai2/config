---
permalink: config/mise/coverage
type: reference
---

# coverage: every `~/.config` entry decided

`../bin/check-coverage` lists every directory and file directly in
`~/.config` (skipping dot names and `*.bak` / `*.bak.*`) and sorts each
into one of three outcomes:

- **tracked**: a `mode = "track"` entry in `mise dot paths` covers it
  (a file entry like `~/.config/herdr/config.toml` covers `herdr`).
- **decided**: a row in the table below says `exclude` (never tracked,
  on purpose) or `owner` (the app owns it: profiles, caches, logins).
- **undecided**: neither. These are the to-do list, PROJECT.md section 2.

A name that is both tracked and decided is a `CONFLICT`: fix one side.
`mise/health` runs it as the `coverage` check (since 2026-11-09, when
every entry was decided), so a new app dir fails `bin/health` until it
gets a row or a track entry. Only skogix's decisions go in the table.

## what's worth tracking (skogix, 2026-12-12)

Going back over the list from before 2026-12-04: track a file only when it
is "actually worth saving", not "simply defaults without any real value".
In practice, a file is tracked when skogix made a choice in it that a fresh
install wouldn't have. Left out: stock files (compared with
`/usr/share/omarchy/config` and `/etc/skel`), files an installer or app
writes by itself, logins, window state, backups. Track files, not whole
folders, so backups and caches don't ride along.

`mise/layout-old-entries.toml` is the old list. Not in `~/.config` and left
out too: `~/.claude/{plans,hooks,themes}`, fish completions, the bash
completions folder (all generated), and `RULES-AND-TOOLS.md` (written by
claude-mem).

## decisions

| name | decision | why |
|---|---|---|
| vivaldi | owner | browser profile (PROJECT.md section 2, never track) |
| opera | owner | browser profile (PROJECT.md section 2) |
| microsoft-edge | owner | browser profile ("edge" in PROJECT.md section 2) |
| Bitwarden | owner | Electron app (PROJECT.md section 2) |
| xyz.block.buzz.app | owner | Buzz app window state only (2026-11-11) |
| Claude | owner | Electron app (PROJECT.md section 2) |
| Signal | owner | Electron app (PROJECT.md section 2) |
| Slack | owner | Electron app (PROJECT.md section 2) |
| discordcanary | owner | Electron app (PROJECT.md section 2) |
| go | owner | cache (PROJECT.md section 2) |
| yay | owner | cache (PROJECT.md section 2) |
| procps | owner | PROJECT.md section 2, never track |
| mpv | owner | empty (PROJECT.md section 2) |
| spotifast | exclude | mostly cached theme colours, rewritten at runtime (2026-12-25) |
| uv | exclude | installer receipt only (untracked 2026-10-27, PROJECT.md section 1) |
| tailscale | exclude | generated ssh_known_hosts for tailnet hosts (untracked 2026-10-27) |
| menus | exclude | generated .menu files (untracked 2026-10-27) |
| ibus | exclude | runtime bus address files only (untracked 2026-10-27) |
| fcitx | exclude | runtime dbus address file only (untracked 2026-10-27) |
| dconf | exclude | binary settings db written by apps; a `dconf dump` export if settings ever matter |
| chromium | owner | browser profile, 4.2G (coverage-triage batch 1, 2026-11-06); a re-usable extension/settings export is a later to-do |
| chromium-headless | owner | headless browser profile (triage batch 1) |
| BraveSoftware | owner | browser profile (triage batch 1) |
| google-chrome | owner | browser profile (triage batch 1) |
| google-chrome-beta | owner | browser profile (triage batch 1) |
| google-chrome-for-testing | owner | browser profile (triage batch 1) |
| google-chrome-unstable | owner | browser profile (triage batch 1) |
| glow | tracked | markdown viewer settings (pager, width, style) chosen by user (2026-12-18) |
| microsoft-edge-dev | owner | browser profile (triage batch 1) |
| heroic | owner | Electron profile and cookies, 1.8G (triage batch 1) |
| Codex | owner | app state, 527M (triage batch 1) |
| Perplexity | owner | Electron profile (triage batch 1) |
| t3code-v2 | owner | Electron profile (triage batch 1) |
| backpass | owner | app state (triage batch 1) |
| Claude-3p | owner | empty, app-created (triage batch 1) |
| age | exclude | `phone-backup.key`, a private key; never in history (triage batch 2) |
| hey-cli | exclude | credential storage; never in history (triage batch 2) |
| pulse | exclude | PulseAudio auth cookie; in history checkpoints 45-655 (2026-10-18..26), removed (triage batch 2) |
| captains-deck-web | exclude | `vapid.json`, a web-push private key; never in history (triage batch 2) |
| containers | owner | `systemd/` is its own repo, declared in `[bootstrap.repos]` (skogai/podman); `nodocker` is an empty marker (triage batch 4) |
| nvim | owner | its own repo since 2026-11-13, declared in `[bootstrap.repos]` (skogai/nvim-omarchy, private); `desktop/nvim.md` |
| skogai | owner | this repo, declared in `[bootstrap.repos]` (skogai2/config) (triage batch 4) |
| Moonlight Game Streaming Project | owner | pairing state: `Moonlight.conf` holds the client certificate and private key (tracked by mistake in checkpoint 984, never published; untracked 2026-11-06) |
| chromium-flags.conf | exclude | holds `--oauth2-client-secret`; track with `encrypt = true` once fnox/age is set up (untracked 2026-11-06) |
| cloudflare | owner | `config/default.json` holds `oauth_token` and `refresh_token`; `state.json` is a device id (triage batch 4, 2026-11-06) |
| aether | owner | `wallhaven.json` holds an `apiKey`; `previous-omarchy-theme` is Omarchy state (triage batch 6) |
| Bitwarden CLI | owner | `data.json` is the vault cache; there's no separate settings file to track (triage batch 1) |
| antigravity | exclude | only `credential-user-scope` so far; look again once it writes settings (triage batch 2) |
| basic-memory | exclude | `config.json` has `milvus_token`, `*_api_key` and `cloud_api_key` fields; track with `encrypt = true` once fnox/age is set up (triage batch 6) |
| astro | owner | telemetry id only (triage batch 6) |
| nextjs-nodejs | owner | telemetry id and salt only (triage batch 6) |
| Hermes | owner | installation id, generated GPU/sandbox fallbacks, Crashpad (triage batch 6) |
| ruflo | owner | `policy-trust/` ledger state only (triage batch 6) |
| Code | owner | VS Code Electron profile; `User/settings.json` can get its own file entry if VS Code is used (triage batch 6) |
| Antigravity IDE | owner | Electron profile: caches, Crashpad, local storage (triage batch 7, 2026-11-09) |
| argc | owner | only `commands/core.sh`, a symlink into the skogai-runner checkout; the runner's packaging owns it (triage batch 7) |
| configstore | owner | npm update-notifier state only (triage batch 7) |
| gtk-4.0 | owner | empty, recreated by GTK apps (triage batch 7) |
| nautilus | owner | empty, recreated by nautilus after the 2026-11-06 delete (triage batch 7) |
| omapets | owner | downloaded Codex pet (`clawd`, codex-pets.net), re-fetchable; no settings (triage batch 7) |
| pangolin | exclude | `pangolin-update-check.json` and empty `logs/` only (triage batch 7) |
| treehouse | exclude | `update-check.json` only (triage batch 7) |
| turborepo | owner | telemetry id only (triage batch 7) |
| verdaccio | exclude | stock default `config.yaml`, never edited; track it once it is (triage batch 7) |
| gliff | exclude | not used (2026-11-10) |
| ponytail | exclude | for now (skogix, 2026-11-11) |
| git-town | owner | per-repo run state only (`<repo>/runlog.json`); git-town config lives in each repo's git config (2026-11-14) |
| carapace | exclude | only an empty `overlays/`; track it once overlays are written (2026-11-14) |
| LM Studio | exclude | for now | 
| 1Password | owner | app database and login (2026-12-12) |
| Antigravity | owner | Electron profile (2026-12-12) |
| KDE | exclude | one empty key (2026-12-12) |
| Omacom | exclude | window state only (2026-12-12) |
| alacritty | exclude | only the font differs, set by `omarchy font set`; ghostty is the terminal in use (2026-12-12) |
| amp | exclude | default settings written by the app (2026-12-12) |
| anthropic | exclude | login ids (2026-12-12) |
| autostart | exclude | written by each app's own "start at login" switch, rest is stock (2026-12-12) |
| bash-screen | exclude | connection details its installer writes (2026-12-12) |
| cactus | exclude | app state (2026-12-12) |
| chrome-flags.conf | exclude | stock (2026-12-12) |
| cliamp | exclude | defaults and play position (2026-12-12) |
| crush | exclude | one hook the omapets plugin installs (2026-12-12) |
| cursor | exclude | defaults (2026-12-12) |
| devin | exclude | login and defaults (2026-12-12) |
| disktree | exclude | one cached value (2026-12-12) |
| ecc2 | exclude | defaults (2026-12-12) |
| fcitx5 | exclude | stock, plus a keyboard profile it derives from Hyprland's (2026-12-12) |
| folio | exclude | same bookmarks as gtk-3.0 (2026-12-12) |
| foot | exclude | only the font differs, set by `omarchy font set` (2026-12-12) |
| gcloud | owner | logins and caches (2026-12-12) |
| gh | exclude | defaults; `hosts.yml` is a login (2026-12-12) |
| gita | exclude | repo list it regenerates; mani has the catalog (2026-12-12) |
| github-copilot | owner | login database (2026-12-12) |
| goose | exclude | the stock extension list; hints are written by concord (2026-12-12) |
| gptme | exclude | example config, plus logins (2026-12-12) |
| gws | exclude | API cache (2026-12-12) |
| hunk | exclude | window state (2026-12-12) |
| hype | exclude | one empty key (2026-12-12) |
| hyprland-mimeapps.list | exclude | stock (2026-12-12) |
| hyprland-preview-share-picker | exclude | stock (2026-12-12) |
| imv | exclude | key bindings from an older Omarchy default (2026-12-12) |
| jellyfin-mpv-shim | exclude | defaults, plus a login (2026-12-12) |
| lazydocker | exclude | empty (2026-12-12) |
| lazygit | exclude | empty (2026-12-12) |
| localsend-cli | exclude | all commented out, plus a private key (2026-12-12) |
| muse | exclude | one MCP entry Plannotator adds (2026-12-12) |
| nushell | exclude | one line rustup adds (2026-12-12) |
| obsidian | owner | Electron profile; vaults have their own storage (2026-12-12) |
| omafin | exclude | server address and login ids (2026-12-12) |
| omakade | exclude | defaults plus a Steam id (2026-12-12) |
| openknowledge | exclude | registry and telemetry it writes itself (2026-12-12) |
| pitchfork | exclude | one namespace pointing at a checkout; projects have their own file (2026-12-12) |
| rbw | exclude | login address, made by `rbw config` (2026-12-12) |
| rtk | exclude | defaults (2026-12-12) |
| rust-analyzer | exclude | one line `mbx` writes (2026-12-12) |
| sandboxes | exclude | first-login state (2026-12-12) |
| skillshare | exclude | synced skills; has its own sync (2026-12-12) |
| starship.toml | exclude | stock (2026-12-12) |
| superpowers | exclude | empty (2026-12-12) |
| t3 | owner | app database (2026-12-12) |
| t3code-backend-recovery | exclude | recovery state (2026-12-12) |
| tcballard | exclude | window size and sort order (2026-12-12) |
| teams-for-linux | owner | Electron profile (2026-12-12) |
| termix | owner | Electron profile and login (2026-12-12) |
| the-agentic-startup | exclude | installed by its plugin (2026-12-12) |
| user-dirs.dirs | exclude | rewritten by xdg-user-dirs; every entry is just the home folder (2026-12-12) |
| user-dirs.locale | exclude | written by xdg-user-dirs (2026-12-12) |
| uwsm | exclude | one file the Bitwarden plugin installs (2026-12-12) |
| vivaldi-snapshot | owner | browser profile (2026-12-12) |
| vlc | exclude | one answered question, rest defaults (2026-12-12) |
| voxtype | exclude | same as Omarchy's default (2026-12-12) |
| wireplumber | exclude | stock (2026-12-12) |
| xdg-desktop-portal | exclude | differs from stock only by a missing final newline (2026-12-12) |
| xournalpp | exclude | defaults (2026-12-12) |
| yai.json | exclude | an API key in plain text, rest defaults (2026-12-12) |
| zen | owner | browser profile (2026-12-12) |
| systemd | owner | every unit in `user/` is written by its tool or linked from a repo; who owns which: `../machine/SKOGAI.md`, user units (2026-12-12) |
| Trae | exclude | only an Agent Hub connection, written by its installer (2026-12-14) |
| Trae CN | exclude | same as Trae (2026-12-14) |
| kilo | exclude | only an Agent Hub connection, written by its installer (2026-12-14) |
| op | owner | empty; the 1Password CLI's folder (2026-12-14) |
| skills-manager | owner | the app's own small settings and lock file (2026-12-14) |
| aw | exclude | written by the tool: update check, workspace list and lock file (2026-12-25) |
| zitadel | exclude | the Zitadel CLI's own notices, telemetry and update check, no choices or logins (2026-12-25) |
