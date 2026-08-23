# Repository Notes

## Desktop Themes

- Desktop color schemes are defined in `theme/schemes/*.toml` using semantic roles.
- The active scheme is recorded in `theme/config.toml`.
- Run `uv run scripts/generate_theme.py` to choose a scheme interactively.
- Run `make theme` to choose a scheme and reload Hyprland, Waybar, and SwayNC.
- Use `uv run scripts/generate_theme.py --scheme <name>` for non-interactive selection and `--list` to see names.
- Run `uv run scripts/generate_theme.py --check` to detect stale generated files.
- The initial catalog contains Nord, Solarized Dark, and Iceberg Dark. Nord is the default.

Theme files are under `.config/hypr/`, `.config/waybar/`, `.config/wofi/`,
and `.config/swaync/`. Tmux is intentionally outside the generated desktop-theme scope.

Generated palette adapters are committed so a fresh checkout works without generation at login:

- `.config/hypr/modules/palette_generated.lua`
- `.config/hypr/palette_generated.conf`
- `.config/waybar/colors.generated.css`
- `.config/wofi/colors.generated.css`
- `.config/swaync/colors.generated.css`

## Theme Conventions

- Do not reintroduce pywal or dependencies on generated files under `.cache/wal/`.
- Do not edit generated palette adapters manually. Change a scheme and rerun the generator.
- Keep component-specific effects such as shadow colors and opacity in the application stylesheet.
- All Waybar variants consume `.config/waybar/colors.generated.css`; do not add variant-local palette literals.
- SwayNC inherits variables from its packaged stylesheet. Its generated adapter must continue to emit modern CSS variables as well as GTK symbolic colors.
- Keep generated outputs deterministic, atomically written, and committed.

Waybar configuration convention:

- `.config/waybar/modules.json` is the shared full module definition.
- Theme configs under `.config/waybar/themes/*/config-*` contain only JSON overrides.
- `.config/waybar/scripts/select.sh` merges the shared config with the selected override using `jq`.

## Verification

- Run `git diff --check` after edits.
- Run `bash -n` for modified shell scripts.
- Run `uv run scripts/generate_theme.py --check` after theme edits.
- Reload Hyprland, Waybar, and SwayNC when testing live desktop changes. Reopen Wofi to test its updated palette.

## KakaoTalk on Wine

- KakaoTalk is installed in the Flatpak Bottles bottle `Kakao`.
- Fedora uses Fcitx5 with `fcitx5-hangul`; the Hyprland environment must use `GTK_IM_MODULE=fcitx`, `QT_IM_MODULE=fcitx`, and `XMODIFIERS=@im=fcitx`.
- The `Kakao` bottle must explicitly define those three variables because Bottles limits the environment inherited by Wine. Its runner baseline is `sys-wine-11.0`.
- Fcitx5's `~/.config/fcitx5/conf/waylandim.conf` is set to `PreferKeyEvent=False`; this makes Fcitx commit composed text rather than forwarding physical key events.
- Korean composition reaches KakaoTalk's preedit display (`ㅇ -> 아 -> 안`), but the committed syllable becomes a space. Fcitx5 detects the Kakao Wayland input context, so the remaining defect is in Wine 11/KakaoTalk Wayland text-input commit handling.
- Do not switch this bottle to `soda-9.0-1`: KakaoTalk reports `Wrong DLL present`. Disabling `winewayland.drv` or forcing an invalid/empty `WAYLAND_DISPLAY` also crashes KakaoTalk. Restore `sys-wine-11.0` and normal Wayland inheritance after such tests.
- Restart with `flatpak kill com.usebottles.bottles`, then launch Bottles and run `KakaoTalk` from the `Kakao` bottle. Set Hangul with `fcitx5-remote -s hangul` when testing.
