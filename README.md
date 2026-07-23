# Hyprland Configuration

Personal [Hyprland](https://hypr.land/) configuration using the Lua-based config format. This setup targets a laptop with a dedicated NVIDIA GPU (GTX 1650) and an external HDMI display.

## Structure

| File | Purpose |
| --- | --- |
| `hyprland.lua` | Main entry point — monitors, look & feel, animations, input, window rules |
| `autostart.lua` | Autostart hook for daemons and apps on `hyprland.start` |
| `keybindings.lua` | All keybindings, dispatches, and media keys |
| `hypridle.conf` | Idle / DPMS / suspend / lock timers |
| `hyprlock.conf` | Lock screen layout, input field, clock, and greeting |
| `hyprpaper.conf` | Wallpaper daemon configuration |
| `hyprlauncher.conf` | App launcher (`hyprlauncher`) prefix |
| `.current-wallpaper` | Symlink to the active wallpaper (consumed by `hyprlock`) |

## Requirements

- Hyprland (build with Lua config support)
- `hypridle`, `hyprlock`, `hyprpaper`, `hyprlauncher`
- `waybar`, `waypaper`, `nm-applet`
- `uwsm` (used to launch all user-level apps)
- `kitty` (terminal), `nautilus` (files), `google-chrome-stable` (browser)
- `grim` + `slurp` + `wl-copy` (screenshots)
- `wpctl` (PipeWire volume), `brightnessctl` (backlight), `playerctl` (media keys)
- `JetBrainsMono Nerd Font` (lock screen clock / greeting)

## Monitors

Defined in `hyprland.lua:20`:

- `eDP-1` — built-in laptop display, `highrr`, scale `1.0`
- `HDMI-A-1` — external display, placed `auto-right` of `eDP-1`
- A fallback block for any additional output

## Keybindings

`mainMod` is `SUPER` (see `keybindings.lua:10`).

### Apps

| Shortcut | Action |
| --- | --- |
| `SUPER + RETURN` | Open terminal (`kitty`) |
| `SUPER + E` | Open file manager (`nautilus`) |
| `SUPER + B` | Open browser (Chrome, Wayland flags) |
| `SUPER + CTRL + RETURN` | Open app launcher (`hyprlauncher`) |
| `SUPER + CTRL + Q` | Power menu (`wlogout`) |
| `SUPER + CTRL + L` | Lock screen (`hyprlock`) |
| `PRINT` | Screenshot region → clipboard |

### Windows

| Shortcut | Action |
| --- | --- |
| `SUPER + Q` | Close focused window |
| `SUPER + M` | Toggle maximized |
| `SUPER + F` | Toggle fullscreen |
| `SUPER + V` | Toggle floating |
| `SUPER + P` | Toggle pseudo-tiling |
| `SUPER + h/j/k/l` | Focus left/down/up/right |
| `SUPER + SHIFT + 0–9` | Move focused window to workspace `0–10` |
| `SUPER + 0–9` | Focus workspace `0–10` |
| `SUPER + S` | Toggle special workspace `magic` |
| `SUPER + SHIFT + S` | Move focused window to `special:magic` |

### Mouse

| Shortcut | Action |
| --- | --- |
| 3-finger horizontal swipe | Switch workspace |
| `SUPER + mouse_down` / `mouse_up` | Focus next/previous occupied workspace (`e+1` / `e-1`) |
| `SUPER + mouse:272` | Drag floating window |
| `SUPER + mouse:273` | Resize floating window |

### Media / Hardware Keys

| Key | Action |
| --- | --- |
| `XF86AudioRaiseVolume` / `LowerVolume` / `Mute` | Volume up/down/mute (PipeWire) |
| `XF86AudioMicMute` | Microphone mute toggle |
| `XF86MonBrightnessUp` / `Down` | Screen backlight ±5% (smooth, 4-step, 2-notify) |
| `XF86AudioNext` / `Prev` / `Play` / `Pause` | `playerctl` media control |

## Input

- Keyboard layouts: `us,ara`, toggled with `grp:win_space_toggle` (Win+Space)
- Touchpad: natural scroll off, `middle_button_emulation` on
- 3-finger horizontal gestures switch workspaces
- A per-device override example is included for `epic-mouse-v1` (commented-style, currently active — adjust as needed)

## Look & Feel

`hyprland.lua:75` — gaps `2/5`, border `2`, rounded corners `10`, drop shadow, blur with vibrancy. Active border is a 45° gradient `rgba(33ccffee) → rgba(00ff99ee)`.

Animations use a small set of Material-style bezier curves (`md3_standard`, `md3_decel`, `md3_accel`, `easeOutExpo`, …) applied to windows, layers, fades, workspaces, and the special workspace.

## Window Rules

- `suppress-maximize-events` — ignore maximize requests from all apps
- `fix-xwayland-drags` — auto-no-focus for empty XWayland windows to fix drag issues
- `move-hyprland-run` — position `hyprland-run` (`SUPER + R`-style launcher) as a floating overlay

## Idle / Lock

`hypridle.conf` timers:

| After | Action |
| --- | --- |
| 8 min (480s) | Dim backlight to 10; turn off keyboard backlight |
| 10 min (600s) | Lock session (`hyprlock`) |
| 11 min (660s) | DPMS off; restore on resume |
| 30 min (1800s) | `systemctl suspend` |

## Wallpaper & Lock Screen

- `hyprpaper.conf` preloads a blank PNG from `ml4w/assets` and applies it to all monitors. Real wallpapers are managed by `waypaper` and pointed to by the `.current-wallpaper` symlink.
- `hyprlock.conf` uses that same symlink as the lock-screen background (blurred + dimmed), with a centered password input, a `JetBrainsMono Nerd Font Bold` clock, and a greeting.

## Autostart

`autostart.lua` runs on `hyprland.start`:

```
nm-applet          # network manager applet
waypaper --restore # restore last wallpaper
waybar             # status bar
hypridle           # idle / DPMS / suspend
```

All apps are launched through `uwsm app -- …` for proper session integration.

## Notes

- The config sets `LIBVA_DRIVER_NAME=nvidia` and `__GLX_VENDOR_LIBRARY_NAME=nvidia` (see `hyprland.lua:50`) for the NVIDIA stack.
- Permissions are left at defaults; commented examples in `hyprland.lua` show how to grant `screencopy` / `plugin` per binary.
- Workspace rules for "no gaps when only one window" / "TV workspace" are present but commented out — uncomment the `hl.workspace_rule` / `hl.window_rule` blocks at the bottom of `hyprland.lua` to enable.
