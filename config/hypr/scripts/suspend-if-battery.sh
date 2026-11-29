#!/bin/bash
# Suspend only when running on battery. Used by hypridle so the machine sleeps
# sooner when it's not plugged in, and later when it is.
#
# Kept as a script rather than an inline `sh -c '...'` in hypridle.conf because
# hypridle hands commands to /bin/sh -c, and nested quoting there is where
# configs quietly break.
[ -r /sys/class/power_supply/ACAD/online ] || exit 0
[ "$(cat /sys/class/power_supply/ACAD/online)" = "0" ] || exit 0

systemctl suspend
