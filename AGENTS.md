# Repository Notes

## Dotfiles layout

- `.config/hypr/` — Hyprland config, authored in **hyprland-lua** (`hyprland.lua` + `modules/*.lua`). Key files: `modules/keybindings.lua` (binds), `modules/look_and_feel.lua` (gaps, decoration, animations — currently disabled), `modules/autostart.lua`, `windowrules.lua`, `hyprlock.conf` (rich: clock, album art, system stats), `hypridle.conf`, `scripts/` (lockstatus.sh, songart.sh, songdetails.sh).
- `.config/waybar/` — status bar with `themes/` (default, experimental, line, zen) and its own `style.css`.
- `.config/wofi/` — Hyprlauncher/Wofi launcher (legacy/backup; see Rofi note below).
- `.config/swaync/` — notifications.
- `.config/fcitx5/` — fcitx5 (Hangul input method) config, tracked in-repo with `~/.config/fcitx5` symlinked to it (same pattern as `.config/hypr`). Key files: `config` (global: hotkeys, `ShareInputState=All`), `profile` (group: keyboard-us + hangul), `conf/hangul.conf` (IME settings), `conf/waylandim.conf`. `conf/cached_layouts` + `crash.log` are generated (gitignored).
- Stack: Fedora, Ghostty (terminal), Nautilus (file manager), Fcitx5 (Hangul input method), uv for Python tooling.

## Input method: Fcitx5 (En/Kr bilingual)

- Single IME stack: **fcitx5 only** (5.1.19, `fcitx5-hangul`). IBus packages coexist but are dormant; fcitx5's IBusFrontend addon serves Wine apps (KakaoTalk). Don't add a second IME daemon.
- Env vars (in `modules/envvars.lua` + `envvars.conf`): `QT_IM_MODULES=wayland;fcitx;ibus` (native Qt Wayland input first), `XMODIFIERS=@im=fcitx`. GTK's global `GTK_IM_MODULE` and Qt's legacy `QT_IM_MODULE` are intentionally unset; use `QT_IM_MODULE=fcitx` per application for Qt5/legacy apps that need Fcitx's platform plugin.
- **Global EN/KR state**: `ShareInputState=All` in `.config/fcitx5/config` — one toggle syncs every window. This was the fix for "Nautilus search / new windows default to English and flip back on focus" (was `No` = per-context state). `ActiveByDefault=False` is deliberate: session starts in English.
- **Keybinds**: `SUPER + SPACE` → `fcitx5-remote -t` (single D-Bus call, ~4ms; toggle EN↔KR globally). Needed because apps can swallow in-app trigger keys. Note `fcitx5 -e toggle` does NOT exist in the Fedora build — only `fcitx5-remote {state, -o, -c, -t}`. Known residual: typing *immediately* after the toggle can leak the first 1–2 chars as English (activation race); see debug below.
- Debug: `fcitx5-remote` (state: 1=English, 2=Hangul), `fcitx5-diagnose`.
  Deep dive: `pkill fcitx5 && ( fcitx5 --verbose "*=5" 2>~/.local/state/fcitx5-repro.log & )`,
  reproduce, then `grep -Ei 'activate|deactivate|Key|commit|hangul' log` —
  shows the exact order of activation vs. key events.
- Tried but **not usable on current build**: Hyprland's native IME (`wayland { input_method = "hyprland-ime-fcitx5" }`, Hyprland 0.47+) — not compiled into the Fedora 0.55.4 binary (`strings /usr/bin/hyprland | grep hyprland-ime` → nothing). Re-check after future Hyprland upgrades; it improves preedit/popup placement on wlroots.
- Backlog (nice, not broken): Hangul **Word Commit** (currently char-by-char), `fcitx5-kim-panel` for a nicer tray UI.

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
