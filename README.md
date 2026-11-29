# Dotfiles

Reference copies of my Arch + Hyprland setup. **Not an installer** — nothing here
runs on its own, nothing symlinks or overwrites anything. Read it, copy what you
want, ignore the rest.

```
config/                 mirrors ~/.config
├── hypr/               Hyprland 0.57.2, Lua config backend
│   ├── hyprland/       framework: env, execs, general, rules, colors, keybinds
│   ├── custom/         my overrides — this is where actual edits happen
│   ├── hypridle.conf   idle ladder: dim → lock → panels off → suspend
│   ├── hyprlock/       lock theme colours
│   └── scripts/        panel-power, backlight, session-wake, suspend-if-battery
├── quickshell/ii/      Quickshell shell (end-4/dots-hyprland base)
│   └── modules/ii/bar/convex/   ← my work, see "Convex bar" below
├── illogical-impulse/  shell user config (config.json)
├── matugen/            colour pipeline: templates + config.toml
├── kitty/ fuzzel/      terminal + launcher
wallpapers/             the 51 wallpapers these colours were generated from
```

Hardware this is tuned for, because most of the weird lines only make sense in
that context: Lenovo LOQ 15IRX11, Intel i5 (UHD 770 = i915 = primary render GPU)
+ RTX 5050 Max-Q (nvidia, drives the external HDMI monitor), two 1920x1080@144
outputs, Arch, Hyprland 0.57.2 with the Lua config build.

## Convex bar

`config/quickshell/ii/modules/ii/bar/convex/` is mine, not upstream:

- `ConvexShape.qml` — the notched bar silhouette (three bulges joined by a 4px
  bezel line). Geometry ported from [minflair](https://github.com/t4lentles5/minflair).
- `ConvexFrame.qml` — desktop bezel (outer rect minus rounded inner rect).
  Also ported from minflair. Currently disabled: `ConvexBar.qml` has
  `frameEnabled: false`.
- `ConvexBar.qml` — the layer-shell host: one full-screen surface per monitor,
  input mask limited to the bar strip so the workspace stays clickable.
- `ConvexBarStrip.qml` — the bar itself, with no window of its own. Used by both
  the bar **and** the lock screen, because Hyprland locks with ext-session-lock
  and the compositor hides every layer surface while locked.
- `ConvexButton.qml`, `ConvexPopup.qml`, `ConvexClockPopup.qml`,
  `ConvexWeatherPopup.qml` — chips, hover popups, calendar.

Bar-only modules are gated with `visible: !root.locked` so they don't get
mirrored onto the lock screen.

## Notable custom bits in `custom/`

- `general.lua` — blur at 2 passes instead of 3 (UHD 770 can't afford 3 at
  1080p144), shadow range 20, `no_hardware_cursors = 1`, VRR off, tearing off,
  direct scanout off. Each entry has a comment saying why, usually after
  measuring it.
- `hypridle.conf` — dim at 2.5 min, lock at 5, panels off at 5.5 (via `wlopm`,
  because Hyprland's own DPMS dispatcher is a no-op on this build), suspend on
  battery at 10, suspend regardless at 30.
- `scripts/` — single-owner backlight handling, resume recovery, and the freeze
  debugging tools (`freeze-watch.sh`, `freeze-snapshot.sh`, `drm-watch.sh`).

## Known issue

Sub-second picture stalls on the nvidia-driven output (audio keeps playing,
input keeps working). Evidence points at KMS page flips not completing —
`drm: Cannot commit when a page-flip is awaiting` bursts in the Hyprland log.
Ruled out: VA-API, browser video pipeline, cursor blits, GPU hangs. Open leads:
`nvidia_drm.fbdev=0`, `AQ_DRM_DEVICES` with the dGPU as primary, or testing with
the external monitor disconnected. Full notes in `hypr/scripts/` tooling.

## Licence

GPL-3.0. The shell configuration is derived from
[end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (GPL-3.0) and the
convex bar geometry from [minflair](https://github.com/t4lentles5/minflair)
(GPL-3.0). Both are GPL-3.0, so this is too. Files I wrote or modified carry an
SPDX header where it matters.
