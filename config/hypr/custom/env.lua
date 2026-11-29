-- Custom environment overrides (sourced after hyprland/env.lua)

-- Primary GPU selection -- DISABLED: by-path node paths make Aquamarine's
-- CBackend::create() throw ("CBackend::create() failed!" -> Hyprland aborts at
-- startup). Aquamarine only accepts literal /dev/dri/cardN node paths.
-- Re-enable with card nodes (nvidia = card0, i915 = card1 on this box) at your
-- own risk; verify with `ls -l /dev/dri/by-path/` after each kernel update.
-- hl.env("AQ_DRM_DEVICES", "/dev/dri/card0:/dev/dri/card1")
