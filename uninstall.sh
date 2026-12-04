#!/bin/bash
# Removes the Game of Life screensaver and brings back Omarchy's own. Run as your user:
#   ./uninstall.sh
set -euo pipefail
overrides="$HOME/.local/share/omarchy-overrides/bin"
conf="$HOME/.config/hypr/hyprland.lua"

rm -f "$HOME/.local/bin/life-screensaver" "$overrides/omarchy-screensaver"
rmdir "$overrides" "$(dirname "$overrides")" 2>/dev/null || true
echo "Removed the screensaver files"

if [[ -f $conf ]] && grep -q "^-- Game of Life screensaver: commands in this folder" "$conf"; then
  backup="$conf.bak.$(date +%s)"
  cp "$conf" "$backup"
  # Drop the block install.sh appended, plus the blank line in front of it.
  awk '
    /^-- Game of Life screensaver: commands in this folder/ { skip = 1; held = ""; next }
    skip && /^hl\.env\("PATH", table\.concat\(kept, ":"\)\)$/ { skip = 0; next }
    skip { next }
    /^$/ { held = held "\n"; next }
    { printf "%s", held; held = ""; print }
  ' "$backup" > "$conf"
  echo "Removed the PATH lines from $conf (backup: $backup)"
fi

if command -v hyprctl >/dev/null && [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
  hyprctl reload >/dev/null
fi
echo "Done. Omarchy's own screensaver is back."
