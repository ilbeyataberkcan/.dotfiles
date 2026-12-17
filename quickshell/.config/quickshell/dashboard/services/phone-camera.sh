#!/bin/sh
# The phone as a webcam: scrcpy streams its camera into the v4l2loopback device labelled "Phone Camera"
# (set up once by bin/scripts/phone-camera-setup.sh). scrcpy runs as a transient user unit, so the stream
# outlives a dashboard restart and its log is in `journalctl --user -u phone-camera`.
#   status              unit state, loopback device, and every process with a camera open
#   start|restart ARGS  check the device and the phone, then run scrcpy with the extra camera ARGS
#   stop | list | why SINCE_EPOCH
unit=phone-camera

loopback() {
    for d in /sys/class/video4linux/video*; do
        [ "$(cat "$d/name" 2>/dev/null)" = "Phone Camera" ] && { echo "/dev/${d##*/}"; return; }
    done
}

case "${1:-}" in
status)
    echo "state=$(systemctl --user is-active "$unit" 2>/dev/null)"
    echo "device=$(loopback)"
    find /proc/[0-9]*/fd -lname '/dev/video*' -printf '%h %l\n' 2>/dev/null | sort -u | while read -r fd dev; do
        pid=${fd#/proc/}; pid=${pid%/fd}
        echo "open=$dev $(cat "/proc/$pid/comm" 2>/dev/null)"
    done
    ;;
start | restart)
    [ "$1" = restart ] && systemctl --user stop "$unit" 2>/dev/null
    shift
    dev=$(loopback)
    [ -n "$dev" ] || { echo "The virtual camera isn't set up: run bin/scripts/phone-camera-setup.sh"; exit 1; }
    adb start-server >/dev/null 2>&1
    case "$(adb get-state 2>&1)" in
    device) ;;
    *unauthorized*) echo "Allow USB debugging on the phone"; exit 1 ;;
    *"more than one"*) echo "More than one phone is connected"; exit 1 ;;
    *) echo "No phone found: plug it in and unlock it"; exit 1 ;;
    esac
    systemctl --user reset-failed "$unit" 2>/dev/null
    exec systemd-run --user --quiet --collect --unit="$unit" --description="Phone camera (scrcpy)" \
        scrcpy --video-source=camera --no-audio --no-window --v4l2-sink="$dev" "$@"
    ;;
stop) systemctl --user stop "$unit" ;;
list)
    [ "$(adb get-state 2>/dev/null)" = device ] || { echo "No phone found"; exit 1; }
    scrcpy --list-camera-sizes 2>&1
    ;;
why) journalctl --user -u "$unit" --since "@${2:-0}" -o cat --no-pager 2>/dev/null | grep -E 'ERROR|error:' | tail -n 1 ;;
*) echo "usage: $0 status|start|restart|stop|list|why" >&2; exit 2 ;;
esac
