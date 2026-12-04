#!/bin/bash
# Installs the Game of Life screensaver for Omarchy. Run as your user, not root:
#   ./install.sh
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
overrides="$HOME/.local/share/omarchy-overrides/bin"
conf="$HOME/.config/hypr/hyprland.lua"

if [[ $EUID -eq 0 ]]; then
  echo "Run this as your normal user, not root." >&2
  exit 1
fi
if [[ ! -f $conf ]]; then
  echo "No $conf found: this needs Omarchy 4.x with the Lua Hyprland config." >&2
  exit 1
fi
if ! command -v python3 >/dev/null; then
  echo "python3 is missing: install it with  omarchy pkg add python  and run this again." >&2
  exit 1
fi

install -Dm755 "$here/life-screensaver" "$HOME/.local/bin/life-screensaver"
install -Dm755 "$here/omarchy-screensaver" "$overrides/omarchy-screensaver"
echo "Installed ~/.local/bin/life-screensaver and $overrides/omarchy-screensaver"

if grep -q "omarchy-overrides/bin" "$conf"; then
  echo "PATH lines already in $conf"
else
  backup="$conf.bak.$(date +%s)"
  cp "$conf" "$backup"
  cat >> "$conf" <<'LUA'

-- Game of Life screensaver: commands in this folder win over Omarchy's (only omarchy-screensaver lives there).
-- Omarchy's envs.lua moves its own bin to the front on every reload, so move this one in front of it each time.
local overrides = os.getenv("HOME") .. "/.local/share/omarchy-overrides/bin"
local kept = { overrides }
for entry in (os.getenv("PATH") or "/usr/local/bin:/usr/bin"):gmatch("[^:]+") do
  if entry ~= overrides then table.insert(kept, entry) end
end
hl.env("PATH", table.concat(kept, ":"))
LUA
  echo "Added PATH lines to $conf (backup: $backup)"
fi

hyprctl reload >/dev/null
errors=$(hyprctl configerrors)
if [[ -n ${errors//[[:space:]]/} ]]; then
  echo "Hyprland reports config errors:" >&2
  echo "$errors" >&2
  exit 1
fi
echo "Done. Try it: Super + Space -> System -> Screensaver"
