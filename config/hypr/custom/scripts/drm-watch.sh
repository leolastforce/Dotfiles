#!/usr/bin/env bash
# Timestamped Hyprland DRM watcher.
# hyprctl round-trip latency does NOT catch a presentation stall (the event loop
# keeps running while frames stop reaching the display), so this watches the
# compositor's own DRM log lines instead, plus the volume of the known
# cross-GPU cursor-blit spam, which spikes when that path is struggling.
set -uo pipefail

out="$HOME/hypr-drm-watch.log"
: > "$out"

log="$(ls -t /run/user/1000/hypr/*/hyprland.log 2>/dev/null | head -1)"
if [ -z "$log" ]; then
    echo "no hyprland log found" >> "$out"
    exit 1
fi

echo "# watching $log since $(date '+%F %T')" >> "$out"

spam=0
last_report=0

tail -n 0 -F "$log" 2>/dev/null | while IFS= read -r line; do
    ts="$(date '+%H:%M:%S')"

    case "$line" in
        *"cursor blit failed"*|*"EGL (blit)"*)
            spam=$((spam + 1))
            now=$(date +%s)
            if [ $((now - last_report)) -ge 10 ]; then
                echo "$ts [spam] cursor-blit failures this window: $spam" >> "$out"
                spam=0
                last_report=$now
            fi
            ;;
        *"drm:"*|*"ERR from"*|*"ERROR"*|*"flip"*|*"Swapchain"*|*"Modesetting"*|*"page-flip"*|*"fence"*|*"explicit"*|*"commit"*)
            clean="${line#*] }"
            clean="${clean#*]: }"
            echo "$ts $clean" >> "$out"
            ;;
    esac
done
