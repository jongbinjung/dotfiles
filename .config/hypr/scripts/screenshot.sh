#!/usr/bin/env bash

set -eu

clipboard_only=0
if [[ "${1:-}" == "--clipboard-only" ]]; then
    clipboard_only=1
fi

hyprshot_args=(-z)
if (( clipboard_only )); then
    hyprshot_args+=(--clipboard-only)
fi

choice=$(printf 'Region\nWindow\nScreen\n' | rofi -dmenu -i -p 'Screenshot') || exit 0

case "$choice" in
    Region)
        hyprshot -m region "${hyprshot_args[@]}"
        ;;
    Window)
        hyprshot -m window "${hyprshot_args[@]}"
        ;;
    Screen)
        hyprshot -m output "${hyprshot_args[@]}"
        ;;
esac
