#!/bin/bash
# Single owner of the internal panel backlight.
#
# Why this exists: hypridle fires on-resume for EVERY listener that fired, in
# config order. Having the dim rule save/restore via brightnessctl -s/-r while
# panel-power.sh saved/restored via its own file meant two different "original"
# values, and the later one (the already-dimmed 10%) won on resume. One script,
# one saved value, idempotent restore -> order stops mattering.

state="${XDG_RUNTIME_DIR:-/tmp}/hypr-backlight.saved"

command -v brightnessctl >/dev/null 2>&1 || exit 0

case "${1:-}" in
    dim)
        # Save the real original only once, even if dim/off both fire.
        [ -s "$state" ] || brightnessctl get > "$state" 2>/dev/null || true
        exec brightnessctl set 10%
        ;;
    off)
        [ -s "$state" ] || brightnessctl get > "$state" 2>/dev/null || true
        exec brightnessctl set 0
        ;;
    restore)
        if [ -s "$state" ]; then
            target=$(cat "$state")
            rm -f "$state"
            exec brightnessctl set "$target"
        fi
        exit 0
        ;;
    *)
        echo "usage: $0 dim|off|restore" >&2
        exit 2
        ;;
esac
