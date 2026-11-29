#!/bin/bash
# Panel power on/off (DPMS).
#
# Hyprland 0.57.2 (Lua config build) has a hl.dsp.dpms() dispatcher, but it is a
# verified no-op: after `hyprctl dispatch 'hl.dsp.dpms({action = "off"})'` the
# kernel still reports /sys/class/drm/card1-eDP-1/dpms = On. So we don't use it.
#
# Preferred: wlopm (zwlr_output_power_management_v1) - real DPMS on all outputs.
# Fallback: hand the internal panel to backlight.sh, which owns the backlight and
# its saved value. Never save/restore brightness here directly - that is what
# broke the dim-then-off-then-resume sequence.

action="${1:-off}"
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

case "$action" in
    on|off) ;;
    *) echo "usage: $0 on|off" >&2; exit 2 ;;
esac

if command -v wlopm >/dev/null 2>&1; then
    if [ "$action" = "off" ]; then
        exec wlopm --off '*'
    else
        exec wlopm --on '*'
    fi
fi

# Fallback: internal panel only (external outputs keep their own backlight).
if [ "$action" = "off" ]; then
    exec "$dir/backlight.sh" off
fi
exec "$dir/backlight.sh" restore
