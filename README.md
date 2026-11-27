# hyprland-configs

Hyprland config for my home Arch machine (three monitors, the left one vertical).
It's a standalone port of my [Omarchy](https://omarchy.org) setup: same keybindings and window rules, with no Omarchy scripts required.
Everything (borders, bar, launcher, terminal, notifications, lock screen, wallpapers) wears one gothic **Gotham** theme, see [Theme](#theme).

Needs a Hyprland version with the Lua config (`hyprland.lua`, `hl.*` API), tested against 0.56.

## Install

```bash
sudo pacman -S --needed \
  kitty dolphin waybar dunst rofi polkit-kde-agent \
  hyprlock hypridle hyprsunset hyprpicker hyprpaper \
  grim slurp satty wf-recorder wl-clipboard cliphist fzf \
  playerctl brightnessctl btop pavucontrol blueman libnotify

git clone https://github.com/Julian314/hyprland-configs ~/.config/hypr
# or symlink an existing checkout:  ln -s ~/Projects/hyprland-configs ~/.config/hypr

# waybar and kitty read their config from the repo
ln -s hypr/waybar ~/.config/waybar
mkdir -p ~/.config/kitty && ln -sf ../hypr/kitty/kitty.conf ~/.config/kitty/kitty.conf
```

Fonts: `ttf-cascadia-mono-nerd` (CaskaydiaMono Nerd Font) for the bar, terminal, menus and wallpapers.

Then log in to Hyprland and check `hyprctl configerrors`.

## Layout

The file split matches Omarchy's `~/.config/hypr`:

| File | What |
|---|---|
| `hyprland.lua` | Entry point; sets the module path and requires the rest |
| `helpers.lua` | `o.bind`, `o.window` and friends, trimmed from Omarchy |
| `monitors.lua` | The three monitors |
| `envs.lua` | Wayland env vars |
| `input.lua` | Swiss German layout, CapsLock = compose, both Shifts = CapsLock |
| `looknfeel.lua` | Omarchy's gaps and animations; Gotham borders, glow and groupbar |
| `windows.lua` | Window rules: opacity (terminals stay opaque, kitty does its own), floating dialogs, PiP, browsers |
| `bindings.lua` | Keybindings |
| `autostart.lua` | polkit, dunst, waybar, hypridle, hyprpaper, cliphist |
| `rofi/` | `gotham.rasi` theme shared by the launcher (`launcher.rasi`), system menu and clipboard menu |
| `kitty/` | `kitty.conf`: Gotham colours, see-through background (symlinked to `~/.config/kitty/kitty.conf`) |
| `dunst/` | `dunstrc`: notifications (crimson frame, gold for critical), loaded with `dunst -config` |
| `hypridle.conf` / `hyprlock.conf` / `hyprsunset.conf` | Idle (lock after 5 min), lock screen, nightlight |
| `waybar/` | Top bar (symlinked to `~/.config/waybar`); bat = launcher, per-monitor workspaces 1-5, clock, ⏻ = system menu |
| `scripts/` | Small replacements for Omarchy menus (rofi): system menu, clipboard; plus screenshot, … |
| `hyprpaper.conf` | Wallpaper per monitor (matched by description) |
| `wallpapers/` | Cheat-sheet wallpapers: vim (left), git (center), LazyVim (right). Edit and rerun `gen_cheatsheets.py` (needs `rsvg-convert`) |

## Keybindings

**SUPER + K** lists all of them. The main ones match Omarchy.

Every monitor has its own workspaces 1-9, like Omarchy on a single screen: SUPER + 1-9 only changes the focused monitor. Under the hood the left monitor holds workspaces 11-19, the center 21-29 and the right 31-39 (`o.monitor_order` in `monitors.lua`).

| Keys | Action |
|---|---|
| SUPER + RETURN | Terminal (kitty) |
| SUPER + SPACE | App launcher (rofi, press again to close) |
| SUPER + ESCAPE | System menu (lock, suspend, logout, reboot, shutdown) |
| SUPER + W | Close window |
| SUPER + T / F / ALT + F / CTRL + F | Float, fullscreen, full width, tiled fullscreen |
| SUPER + J / P / O / L | Toggle split, pseudo, pop out (float + pin), dwindle↔scrolling |
| SUPER + arrows / SHIFT + arrows | Focus / swap windows |
| SUPER + 1-9 / SHIFT + 1-9 | Workspace N on this monitor / move window there |
| SUPER + ALT + 1-3 | Focus monitor 1-3 (left to right) |
| SUPER + SHIFT + ALT + 1-3 | Move window to monitor 1-3 |
| SUPER + TAB / SHIFT + TAB / CTRL + TAB | Next / previous / former workspace on this monitor (also SUPER + scroll) |
| ALT + TAB | Next window on this workspace |
| CTRL + ALT + TAB | Focus next monitor |
| SUPER + S / ALT + S | Scratchpad / move window to scratchpad |
| SUPER + G | Group windows (tabs) |
| SUPER + ' / ^ (+SHIFT, +ALT, +CTRL) | Resize |
| SUPER + C / V / X | Universal copy / paste / cut (works in terminals too) |
| SUPER + CTRL + V | Clipboard history |
| SUPER + B / ALT + B | LibreWolf / Firefox |
| SUPER + SHIFT + B / SHIFT + ALT + B | LibreWolf / Mullvad Browser |
| SUPER + SHIFT + F / N / D | Dolphin / editor / Discord |
| PRINT / ALT + PRINT / SUPER + PRINT | Screenshot (satty) / screen recording / colour picker |
| SUPER + comma (+SHIFT, +CTRL, +ALT) | Dismiss / dismiss all / silence / invoke notification |
| SUPER + CTRL + L / I / N | Lock / toggle idle lock / toggle nightlight |
| SUPER + CTRL + A / B / T | Audio / Bluetooth / btop |
| SUPER + SHIFT + SPACE | Toggle waybar |
| SUPER + BACKSPACE / SHIFT + BACKSPACE | Toggle window transparency / gaps |

Kitty: **CTRL + SHIFT + A**, then **M** / **L** makes the terminal background more / less see-through (**1** opaque, **D** back to default).

Not ported: Omarchy's web-app and preinstalled-app keys (ChatGPT, HEY, Spotify, Signal, …), theme/background menus, reminders, the bar panels, laptop lid/display/touchpad keys and voxtype.

## Theme

**Gotham**: black and charcoal, blood-crimson accents, bat-signal gold used sparingly. Sharp corners, CaskaydiaMono Nerd Font everywhere.

| Name | Hex | Used for |
|---|---|---|
| void | `#0a0a0c` | base background |
| crypt | `#141317` | bar, menus, notifications, cards |
| ash | `#2a2328` | inactive borders, separators |
| bone | `#e6dfd3` | text |
| dust | `#8a8088` | muted text |
| crimson | `#b3121f` | active border, prompts, frames |
| blood | `#5c0a12` | dark end of the border gradient |
| bat-gold | `#e8b923` | focused workspace, menu selection, critical notifications |

The terminal is see-through (`background_opacity 0.72` in `kitty/kitty.conf`) so the cheat-sheet wallpaper shows behind it; blur stays off so the sheet stays readable.
