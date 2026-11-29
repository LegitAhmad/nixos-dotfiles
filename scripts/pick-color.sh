#!/usr/bin/env bash
# Pick a color from the screen and copy it to the clipboard as #RRGGBB.
# Uses slurp (pixel selection) + grim (1x1 capture); works on any compositor
# supporting the wlr layer-shell and screencopy/ext-image-copy-capture
# protocols (niri, Hyprland, Sway, ...). Cancel with Escape.
set -euo pipefail

selection="$(slurp -p)" || exit 0
[ -n "$selection" ] || exit 0

# Binary PPM: three header lines, then raw RGB bytes; the last 3 bytes are
# the single captured pixel.
rgb="$(grim -g "$selection" -t ppm - | tail -c 3 | od -An -tx1 | tr -d ' \n')"
color="#${rgb}"

printf '%s' "$color" | wl-copy -n
notify-send -u low -h string:x-canonical-private-synchronous:pick-color "Color picker" "$color"
