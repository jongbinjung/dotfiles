#!/usr/bin/env bash
# Toggle fcitx5 between Korean (ON) and English (OFF), globally.
# `fcitx5 -e toggle` doesn't exist in the Fedora build, and fcitx5-remote has
# no plain "toggle" verb (only -o/-c), so we branch on the current state.
set -euo pipefail

state="$(fcitx5-remote)"
if [ "$state" = "2" ]; then
    fcitx5-remote -c
else
    fcitx5-remote -o
fi
