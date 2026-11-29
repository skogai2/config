---
permalink: config/desktop/kitty
type: reference
---

# kitty

Omarchy's defaults are `/etc/xdg/kitty/kitty.conf`, loaded first. Ours is
`~/.config/kitty/kitty.conf`, which includes the Omarchy theme, then
`kitty.local.conf`, then sets its own font (BitstromWera Nerd Font, 11), so
the font lines win. All four files in `~/.config/kitty/` are tracked by mise
dotfiles (track, autosave).

## kitty.local.conf

Nothing included it until 2026-11-29, so none of it applied. It's an older
full config: macOS-only options in it do nothing here, and some keys are
mapped more than once (the last one wins). What it changes from Omarchy's
defaults, from a before/after diff of the effective config:

- Layouts: only `splits` and `stack`.
- Keys (`kitty_mod` = ctrl+shift):
  - `enter`: horizontal split in the last reported folder.
  - `h` / `l`: previous / next window. `alt+j` / `alt+k`: move window.
  - `t` starts a sequence: `t>n` tab title, `t>enter` new tab, `t>w` close
    tab, `t>1` / `t>2` go to tab, `t>h` / `t>l` previous / next tab.
  - `a`: next layout. `space`: toggle stack.
  - `k` / `j` / `u` / `d`: scroll a line or a page. `p` / `n`: previous /
    next prompt.
  - `g`: lazygit in a split. `r`: reload config. `f11`: fullscreen.
- Mouse: copy on select, right click copies, ctrl+click opens links.
- Look: 90% opacity with blur 25, 150% line height, beam cursor (system
  blink rate), inactive windows' text at 70%, 100000 lines of scrollback.

Turned off inside it, each with a comment saying why:

- `include current-theme.conf`: would override the Omarchy theme.
- `allow_remote_control yes` and `listen_on unix:/tmp/kitty`: Omarchy
  already sets remote control; these would move its socket.
- `startup_session default_session.kitty`: the file doesn't exist.
- `include kitty.local.conf`: the file included itself.

## remote control

Omarchy sets `allow_remote_control socket-only` on
`unix:${XDG_RUNTIME_DIR}/omarchy-kitty-{kitty_pid}`, so agents can drive
kitty from outside it, while programs inside it can't through their output:

```sh
kitty @ --to unix:$XDG_RUNTIME_DIR/omarchy-kitty-$(pgrep -x kitty) ls
```

`load-config` applies config edits to the running kitty; `get-text`,
`send-text` and `launch` read and drive windows.

## gotchas

- `ctrl+shift+/` runs `fzf-ksb-find`, which isn't installed, so it fails
  until it is.
- `symbol_map` points at the `nonicons` font, which isn't installed; those
  glyphs fall back to other fonts.
- kitty 0.51 has no `--debug-config` flag. To print the effective config,
  run a script with `kitty +launch` that calls
  `kitty.config.load_config(*kitty.cli.default_config_paths(()))`.
