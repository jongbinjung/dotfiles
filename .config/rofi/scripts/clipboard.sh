#!/usr/bin/env bash
set -euo pipefail

show_status() {
  printf '%s\0nonselectable\x1ftrue\x1fpermanent\x1ftrue\n' "$1"
}

case "${ROFI_RETV:-0}" in
  0)
    printf '\0no-custom\x1ftrue\n'

    if ! command -v cliphist >/dev/null || ! command -v wl-copy >/dev/null; then
      show_status 'Clipboard history needs cliphist and wl-clipboard.'
      exit 0
    fi

    if ! history=$(cliphist list) || [[ -z "$history" ]]; then
      show_status 'No clipboard history available. Copy some text to get started.'
      exit 0
    fi

    printf '\0message\x1fEnter to copy  ·  Esc to close\n'
    while IFS= read -r row; do
      id=${row%%$'\t'*}
      preview=${row#*$'\t'}
      preview=${preview//[[:cntrl:]]/ }
      printf '%s\0info\x1f%s\n' "$preview" "$id"
    done <<< "$history"
    ;;
  1)
    id=${ROFI_INFO:-}
    if [[ ! "$id" =~ ^[0-9]+$ ]]; then
      exit 0
    fi

    # Decode completely before replacing the clipboard. Cliphist can return
    # success with zero bytes if an entry was removed after Rofi listed it.
    if ! payload=$(mktemp "${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/rofi-clipboard.XXXXXX"); then
      show_status 'Could not prepare the clipboard item. Reopen the picker to try again.'
      exit 0
    fi
    trap 'rm -f -- "$payload"' EXIT

    if ! cliphist decode "$id" > "$payload" || [[ ! -s "$payload" ]]; then
      show_status 'This clipboard item is no longer available. Reopen the picker to refresh.'
    elif ! wl-copy --type 'text/plain;charset=utf-8' < "$payload" >/dev/null; then
      show_status 'Could not copy the item. Reopen the picker to try again.'
    fi
    ;;
esac
