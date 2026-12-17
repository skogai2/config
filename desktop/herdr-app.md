---
permalink: config/desktop/herdr-app
type: reference
---

# herdr-app

Where the Herdr desktop app sits among the desktop's layers, and its keys.
Setup, installed layouts/mods and their gotchas: `../agents/herdr-app.md`.

## Its place (agreed 2026-12-17)

herdr-app replaces the herdr TUI: it is the terminal and the multiplexer in
one window, so it takes kitty's and tmux/herdr's layers at once.

| Layer | Program | Modifier |
|---|---|---|
| Window manager | Hyprland | `Super` windows, `Super+Ctrl` workspaces, `Super+Shift` move, `Super+Space` Omarchy menu |
| Terminal | kitty | `ctrl+shift`, the same scheme as `Super` but for kitty |
| Multiplexer | tmux, the herdr TUI, now herdr-app | prefix `ctrl+space` (tmux also `ctrl+b`), `Alt+hjkl` |
| Editor | nvim | leader `space` |

The herdr TUI and herdr-app don't share terminals: the TUI has its own
server (`~/.config/herdr/herdr.sock`), herdr-app runs on herdr-core (`hc`).

Open: how Hyprland starts it (in place of the TUI on `Super+Ctrl+Return`,
or always on workspace 2). Until then `Super+Ctrl+Return` and `Super+grave`
still open the herdr TUI in kitty.

## Keys

Same as the herdr TUI (`../agents/herdr.md`), which mirrors tmux:

| Keys | Action |
|---|---|
| `ctrl+space` | prefix menu (`mods/skogix-prefix`, keys in its `bindings.js`) |
| `Alt+hjkl` | focus pane |
| `Alt+Shift+hjkl` | resize pane (`pane.resize`; was `pane.swap` until 2026-12-17) |

Herdr's own `ctrl+shift` keys are placeholders, not agreed: kept until
herdr-app gets a real layout of its own.

## Keeping it

- `omarchy-refresh-herdr-app` (also run by Omarchy migrations, as on
  2026-11-27) replaces `keys.json` with Omarchy's default, leaving
  `keys.json.bak.<epoch>`. It leaves a symlinked `keys.json` alone.
- `ctrl+alt+shift+escape` is Herdr's escape hatch: it sets the shown layout
  and `keys.json` aside as `*.reset-<epoch>` (last: 2026-12-11).
- Check: `jq -r '.global["ctrl-space"]' ~/.config/herdr-app/keys.json`
  prints `mod.open:skogix-prefix`.
