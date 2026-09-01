# Repository Notes

## Dotfiles layout

- `.config/hypr/` — Hyprland config, authored in **hyprland-lua** (`hyprland.lua` + `modules/*.lua`). Key files: `modules/keybindings.lua` (binds), `modules/look_and_feel.lua` (gaps, decoration, animations — currently disabled), `modules/autostart.lua`, `windowrules.lua`, `hyprlock.conf` (rich: clock, album art, system stats), `hypridle.conf`, `scripts/` (lockstatus.sh, songart.sh, songdetails.sh).
- `.config/waybar/` — status bar with `themes/` (default, experimental, line, zen) and its own `style.css`.
- `.config/wofi/` — Hyprlauncher/Wofi launcher (legacy/backup; see Rofi note below).
- `.config/swaync/` — notifications.
- Stack: Fedora, Ghostty (terminal), Nautilus (file manager), Fcitx5 (Hangul input method), uv for Python tooling.

## App launcher: Rofi (experiment, started 2026)

- **Rofi 2.0.0 from the Fedora repo** is the active app launcher (replaces Hyprlauncher). It is Wayland-native (`libwayland-client` linked). Installed via `sudo dnf install rofi` (user has no passwordless sudo).
- Keybinds (in `.config/hypr/modules/keybindings.lua`):
  - `SUPER + R` → `rofi -show drun` (app launcher)
  - `SUPER + SHIFT + R` → `rofi -show combi` (apps + run + windows)
- Config/theme: `.config/rofi/config.rasi` + `.config/rofi/themes/desk.rasi`.
- **The desk theme is hand-synced to the active scheme (Nord) and is NOT part of the generated-adapter pipeline.** If the active color scheme changes, `themes/desk.rasi` must be updated to match (or better: add a `rofi` output section to the theme generator and regenerate).
- **Reverting to Hyprlauncher:** set `menu = "hyprlauncher"` in `keybindings.lua` (the old line is in a comment there) and drop the combi bind. No uninstall needed.

## Conventions / preferences

- Terminal-first ricing: theme changes should be driven by `theme/schemes/*.toml` + the theme generator, not by hand-editing app configs.
- Prefer zero-sudo installs; when needed, have the user run the dnf/sudo command.
- Keep experiments low-impact and easy to revert (single-line swaps, comments left in place).
- `git` history is the primary record of ricing changes; prefer committing config files over ad-hoc overrides.

## WIP / backlog (brainstorm 2026-07)

Ideas discussed, not yet done:

- [ ] Re-enable Hyprland animations in `look_and_feel.lua` (currently `enabled = false`; hyprlock already has nice beziers to copy, e.g. `swift 0.55,0,0.1,1`).
- [ ] `scripts/generate_theme.py --cycle` for a theme-cycling keybind (e.g. `SUPER + SHIFT + T`).
- [ ] Wofi/Rofi "actions" mode for system tasks (lock, suspend, theme-cycle, reload) bound to a second key.
- [ ] Additional schemes in `theme/schemes/`: e.g. Catppuccin Mocha, Tokyo Night, Everforest.
- [ ] hyprpaper (not installed; `force_default_wallpaper = -1`) for random/multi-theme wallpapers.
- [ ] hyprsunset for a warm-mode / blue-light toggle.
- [ ] hyprpicker for picking colors into new schemes.
- [ ] Quick-tile submap and/or window-action submap (float, kill, move) in `keybindings.lua`.
- [ ] Rofi theme generator adapter (see launcher note above).
