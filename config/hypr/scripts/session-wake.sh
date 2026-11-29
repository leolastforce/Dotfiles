#!/bin/bash
# Runs after resume (hypridle after_sleep_cmd).
# 1. Bring the panels back - resume can leave DPMS off, which looks like a dead
#    laptop until you press a key.
# 2. Re-focus the lock screen. Hyprland/the shell can lose keyboard focus on the
#    lock surface after waking; this hands it back so typing the password works.
set -u
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

"$dir/panel-power.sh" on || true
qs -c ii ipc call lock focus >/dev/null 2>&1 || true

exit 0
