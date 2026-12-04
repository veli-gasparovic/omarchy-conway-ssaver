# Conway's Game of Life screensaver for Omarchy

A drop-in replacement for the [Omarchy](https://omarchy.org) screensaver. Conway's Game of Life runs full screen in the same chunky, retro half-block pixels as Omarchy's own screensaver.

Every 20 seconds, the Omarchy logo or the current time is built out of pixels with a retro effect (random sequence, wipe, rain, or converge). A highlight sweeps across it, and then the colony eats it.

<!-- demo video goes here -->

- Uses the colors of your current Omarchy theme, and changes with it.
- Uses your own logo from `~/.config/omarchy/branding/screensaver.txt`.
- When the board dies out or goes quiet, a fresh splash of cells reseeds it.
- Light on the CPU: about 2% of one core. Plain Python, no dependencies.
- Behaves like the stock screensaver: any key ends it on every monitor at once, the mouse cursor hides while it runs, and every monitor gets its own board.

## Requirements

- Omarchy 4.x, with the Lua Hyprland config (`~/.config/hypr/hyprland.lua`). Tested on Omarchy 4.5.
- Python 3, which Omarchy normally has. If it's missing: `omarchy pkg add python`.

## Install

```bash
git clone https://github.com/veli-gasparovic/omarchy-conway-ssaver
cd omarchy-conway-ssaver
./install.sh
```

From then on, Omarchy starts it whenever it would start its own screensaver. To try it right away, open Super + Space → System → Screensaver, or run `omarchy-launch-screensaver force`.

You can also run `life-screensaver` in any terminal, and any key exits.

## Uninstall

```bash
./uninstall.sh
```

This removes both files and the lines `install.sh` added to `hyprland.lua`, so Omarchy's own screensaver comes back. A backup of `hyprland.lua` is kept next to it.

## How it works

Omarchy's screensaver opens a terminal on every monitor, and that terminal runs a command named `omarchy-screensaver`. Omarchy has no setting for which program runs there, so this project installs its own `omarchy-screensaver` and makes sure Hyprland finds it first:

- `~/.local/bin/life-screensaver`: the screensaver itself.
- `~/.local/share/omarchy-overrides/bin/omarchy-screensaver`: a three-line wrapper that starts `life-screensaver`. It falls back to Omarchy's own screensaver if `life-screensaver` is missing.
- A short block at the end of `~/.config/hypr/hyprland.lua`. It moves that folder to the front of Hyprland's `PATH` every time the config loads. The block runs on every load because Omarchy moves its own folder to the front on every load, too.

Omarchy's package files are never touched, so `omarchy update` doesn't undo the install. If a future Omarchy changes how its screensaver starts, run `./uninstall.sh`, and Omarchy's own screensaver comes back.

## Tweaking

The settings at the top of `life-screensaver` (under `tweakables`) control the speed, how often the logo or clock appears, the seed density, and when the board reseeds. Edit the copy in `~/.local/bin/`, or edit this repo's copy and run `./install.sh` again.

`life-screensaver --bench` measures how fast the simulation runs on your machine.

## License

MIT
