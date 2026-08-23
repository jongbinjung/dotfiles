#!/bin/bash
set -o pipefail

if ! playerctl status >/dev/null 2>&1; then
    exit 0
fi

status=$(playerctl status 2>/dev/null)
artist=$(playerctl metadata artist 2>/dev/null)
title=$(playerctl metadata title 2>/dev/null)
text="$title"
[[ -n "$artist" && -n "$title" ]] && text="$artist - $title"

if [[ "$status" == "Playing" ]]; then
    icon="󰏤"
else
    icon="󰐊"
fi
jq -cn --arg text "$icon" --arg tooltip "$status: $text" '{text:$text,tooltip:$tooltip}'
