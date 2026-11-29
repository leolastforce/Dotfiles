#!/usr/bin/env bash
# Freeze snapshot — hit the keybind the moment something freezes.
# Ordered fast-to-slow on purpose: timestamp + screenshots happen in the first
# few hundred ms, because a freeze can end before a slow capture finishes.
set -uo pipefail

out_dir="$HOME/freeze-snap"
mkdir -p "$out_dir"
stamp="$(date '+%Y%m%d-%H%M%S')"
out="$out_dir/$stamp.log"
t_start=$(date '+%H:%M:%S.%3N')

{
    echo "### freeze snapshot  t0=$t_start"
    echo

    # ---- fastest first: is the screen actually static? ----
    echo "## screen repaint check"
    if [ -n "${FREEZE_SHOT:-}" ] && [ -f "${FREEZE_SHOT}" ]; then
        # Captured by freeze-watch the instant it saw the still run — no second
        # screencopy here, both to avoid contention and because the watcher's
        # consecutive identical hashes already prove the output was frozen.
        cp -f "$FREEZE_SHOT" "$out_dir/$stamp-frozen.png" 2>/dev/null \
            && echo "  frozen frame: $(basename "$out_dir/$stamp-frozen.png")  (output=${FREEZE_OUTPUT:-?})"
    else
        geom=$(hyprctl monitors -j 2>/dev/null | python3 -c 'import json,sys
try:
    ms = json.load(sys.stdin)
    m = ms[0]
    print(f"{m["x"]},{m["y"]} {m["width"]}x{m["height"]}")
except Exception:
    pass' 2>/dev/null)
        for tag in a b; do
            timeout 3 grim -g "$geom" -t png "$out_dir/$stamp-$tag.png" 2>/dev/null \
                || echo "  grim $tag FAILED/timed out"
            [ "$tag" = "a" ] && sleep 0.4
        done
        echo "  t1=$(date '+%H:%M:%S.%3N')"
        if [ -f "$out_dir/$stamp-a.png" ] && [ -f "$out_dir/$stamp-b.png" ]; then
            python3 - "$out_dir/$stamp-a.png" "$out_dir/$stamp-b.png" 2>/dev/null <<'PYEOF'
import sys
from PIL import Image, ImageChops
a = Image.open(sys.argv[1]).convert("RGB")
b = Image.open(sys.argv[2]).convert("RGB")
d = ImageChops.difference(a, b)
px = list(d.getdata())
mean = sum(sum(p) for p in px) / (len(px) * 3)
print(f"  {a.size[0]}x{a.size[1]}  mean pixel delta over 0.4s: {mean:.2f}")
print("  => SCREEN FROZEN" if mean < 1.0 else "  => still repainting")
PYEOF
        fi
    fi

    echo

    echo "## focused window"
    hyprctl activewindow -j 2>/dev/null | jq -c '{class, title, at, size, pid, mapped}'

    echo
    echo "## audio still playing?"
    pactl list short sink-inputs 2>/dev/null | wc -l | xargs echo "  active streams:"

    echo
    echo "## drm watcher, last 12 lines (timestamped)"
    tail -12 "$HOME/hypr-drm-watch.log" 2>/dev/null | sed 's/^/  /'

    echo
    echo "## gpus"
    nvidia-smi --query-gpu=utilization.gpu,power.draw,clocks.gr,temperature.gpu --format=csv,noheader 2>/dev/null | sed 's/^/  nv: /'
    [ -r /sys/class/drm/card1/device/gt/gt0/rps/cur_freq ] && echo "  i915 cur_freq: $(cat /sys/class/drm/card1/device/gt/gt0/rps/cur_freq)"

    echo
    echo "## top cpu"
    ps -eo pcpu,comm --sort=-pcpu 2>/dev/null | head -6 | sed 's/^/  /'

    echo
    echo "## mapped windows"
    hyprctl clients -j 2>/dev/null | jq -r '.[] | select(.mapped) | "  \(.class)\t\(.at)\tws=\(.workspace.name)"'

    echo
    echo "## hyprland log tail"
    log="$(ls -t /run/user/1000/hypr/*/hyprland.log 2>/dev/null | head -1)"
    if [ -n "$log" ]; then
        tail -15 "$log" | sed 's/^.*\]\: //' | sed 's/^/  /'
    fi

    # ---- slowest last ----
    echo
    echo "## kernel messages, last 2 min"
    journalctl -k --since "-2 min" --no-pager 2>/dev/null | grep -viE "audit|r8169" | tail -15 | sed 's/^/  /'

    echo
    echo "### done t1=$(date '+%H:%M:%S.%3N')"
} > "$out" 2>&1

notify-send -a "Shell" "Freeze snapshot saved" "$(basename "$out")" 2>/dev/null
echo "$out"
