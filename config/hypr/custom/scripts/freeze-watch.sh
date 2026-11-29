#!/usr/bin/env bash
# Sub-second freeze detector, per output.
#
# The whole point is to ignore an idle screen. A freeze is "content that was
# continuously animating goes byte-identical and then comes back", so a static
# run only counts if it is *preceded* by real motion. Idle desktops, paused
# videos and agent-harness pauses therefore produce nothing, while a stalled
# compositor output produces a timestamped hit.
set -uo pipefail

out="$HOME/freeze-watch.log"
shotdir="${XDG_RUNTIME_DIR:-/tmp}/freeze-shots"
mkdir -p "$shotdir"
: > "$out"

sample_interval=0.02
armed_motion=8        # ~0.7s of continuous change before a still run counts
near_miss=2           # 2 identical samples -> save one frame, log it
fire_at=4             # 4 identical samples (~0.35s) -> full snapshot
dedupe=10             # seconds between snapshots for the same output

hash_output() { timeout 3 grim -o "$1" -t ppm - 2>/dev/null | md5sum | cut -d' ' -f1; }
audio_streams() { pactl list short sink-inputs 2>/dev/null | wc -l; }
log() { echo "$(date '+%H:%M:%S.%3N') $*" >> "$out"; }
now_ms() { date '+%s%3N'; }

outputs=$(hyprctl monitors -j 2>/dev/null | python3 -c 'import json,sys
print(" ".join(m["name"] for m in json.load(sys.stdin)))' 2>/dev/null)
[ -z "$outputs" ] && { log "# no outputs found"; exit 1; }

log "# watching $outputs since $(date '+%F %T') (still counts only after ${armed_motion} moving samples; fire at ${fire_at})"

declare -A prev cnt started motion armed fired shot last_fire pos_at_start
iter=0

while :; do
    iter=$((iter + 1))
    for o in $outputs; do
        h=$(hash_output "$o")
        now=$(date '+%H:%M:%S.%3N')

        if [ -z "$h" ]; then
            log "[$o] GRIM-TIMEOUT (screencopy did not answer in 3s)"
            cnt[$o]=0; started[$o]=""; armed[$o]=0; fired[$o]=0; motion[$o]=0; prev[$o]=""
            continue
        fi

        if [ "${prev[$o]:-}" = "$h" ]; then
            cnt[$o]=$(( ${cnt[$o]:-0} + 1 ))
            if [ "${cnt[$o]}" -eq 1 ]; then
                started[$o]="$now"
                # arm only if we were actually watching motion right before
                if [ "${motion[$o]:-0}" -ge "$armed_motion" ]; then armed[$o]=1; else armed[$o]=0; fi
            fi

            if [ "${armed[$o]:-0}" -eq 1 ]; then
                if [ "${cnt[$o]}" -eq 1 ]; then
                    pos_at_start[$o]=$(hyprctl cursorpos 2>/dev/null)
                fi

                if [ "${cnt[$o]}" -eq "$near_miss" ]; then
                    shot[$o]="$shotdir/frozen-$o-$(date '+%H%M%S').png"
                    timeout 3 grim -o "$o" -t png "${shot[$o]}" 2>/dev/null || shot[$o]=""
                    log "[$o] STILL after motion (from ${started[$o]})"
                fi

                if [ "${cnt[$o]}" -ge "$fire_at" ] && [ "${fired[$o]:-0}" -eq 0 ]; then
                    lastm="${last_fire[$o]:-0}"
                    if [ $(( $(now_ms) - lastm )) -ge $((dedupe * 1000)) ]; then
                        fired[$o]=1
                        last_fire[$o]=$(now_ms)
                        streams=$(audio_streams)
                        log "[$o] FROZEN from ${started[$o]} (audio-streams=$streams) -> snapshot"
                        FREEZE_SHOT="${shot[$o]:-}" FREEZE_OUTPUT="$o" \
                            "$HOME/.config/hypr/custom/scripts/freeze-snapshot.sh" >/dev/null 2>&1
                    else
                        fired[$o]=1
                    fi
                fi
            fi
            motion[$o]=0
        else
            if [ "${armed[$o]:-0}" -eq 1 ] && [ "${cnt[$o]:-0}" -ge "$near_miss" ]; then
                pos_now=$(hyprctl cursorpos 2>/dev/null)
                if [ "${pos_at_start[$o]:-}" = "$pos_now" ]; then
                    moved="cursor DID NOT move"
                else
                    moved="cursor moved ${pos_at_start[$o]:-?} -> $pos_now"
                fi
                log "[$o] RESUMED (was still ${started[$o]} -> $now; $moved)"
            fi
            cnt[$o]=0; started[$o]=""; armed[$o]=0; fired[$o]=0
            motion[$o]=$(( ${motion[$o]:-0} + 1 ))
            if [ "${motion[$o]}" -gt "$armed_motion" ]; then motion[$o]=$armed_motion; fi
        fi

        prev[$o]="$h"
    done

    if [ $((iter % 100)) -eq 0 ]; then log "# heartbeat samples=$iter"; fi
    sleep "$sample_interval"
done
