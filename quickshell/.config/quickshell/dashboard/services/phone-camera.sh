#!/bin/sh
# The phone as a webcam: scrcpy streams its camera into the v4l2loopback device labelled "Phone Camera"
# (set up once by bin/scripts/phone-camera-setup.sh). scrcpy runs as a transient user unit, so the stream
# outlives a dashboard restart and its log is in `journalctl --user -u phone-camera`.
#   status              unit state, loopback device, plugged-in phones, and every process with a camera open
#   start|restart ARGS  check the device and the phone (asking it to allow USB debugging), then run scrcpy with
#                       ARGS. Progress goes to stdout one line at a time; on failure the last line says why.
#   stop | list | why SINCE_EPOCH
unit=phone-camera

loopback() {
    for d in /sys/class/video4linux/video*; do
        [ "$(cat "$d/name" 2>/dev/null)" = "Phone Camera" ] && { echo "/dev/${d##*/}"; return; }
    done
}

# Serials of plugged-in phones with USB debugging on: an interface of class ff, subclass 42, protocol 01 (adb).
usb_phones() {
    for i in /sys/bus/usb/devices/*:*; do
        [ "$(cat "$i/bInterfaceClass" "$i/bInterfaceSubClass" "$i/bInterfaceProtocol" 2>/dev/null | tr -d '\n')" = ff4201 ] &&
            cat "${i%:*}/serial" 2>/dev/null
    done
}

# Serials of plugged-in phones without USB debugging: a media-transfer interface (06/01/01, MTP or PTP) and no adb one.
usb_no_debug() {
    adb=$(usb_phones)
    for i in /sys/bus/usb/devices/*:*; do
        [ "$(cat "$i/bInterfaceClass" "$i/bInterfaceSubClass" "$i/bInterfaceProtocol" 2>/dev/null | tr -d '\n')" = 060101 ] || continue
        serial=$(cat "${i%:*}/serial" 2>/dev/null)
        case " $adb " in *" $serial "*) ;; *) echo "$serial" ;; esac
    done
}

case "${1:-}" in
status)
    echo "state=$(systemctl --user is-active "$unit" 2>/dev/null)"
    for serial in $(usb_phones); do echo "usb=$serial"; done
    for serial in $(usb_no_debug); do echo "nodebug=$serial"; done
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
    state=$(adb get-state 2>&1)
    case "$state" in
    *unauthorized*)
        # The phone shows "Allow USB debugging?" when adb sends it the key, and only while unlocked. A dismissed or
        # missed prompt never comes back on its own; a fresh server sends the key again. (`adb reconnect` instead
        # resets the USB device, and the server then loses it.)
        echo "Unlock the phone and tap Allow…"
        adb kill-server >/dev/null 2>&1
        sleep 1 # the old server lets go of its port a moment after kill-server returns
        adb start-server >/dev/null 2>&1
        # adb wait-for-device gives up on an unauthorized phone, so poll until it is allowed (or 45 s pass).
        for _ in $(seq 45); do
            state=$(adb get-state 2>&1)
            case "$state" in device | *"more than one"*) break ;; esac
            sleep 1
        done
        ;;
    *"no devices"* | *"not found"*)
        # Plugged in a moment ago: the server can take a few seconds to list it.
        if [ -n "$(usb_phones)" ]; then
            echo "Waiting for the phone…"
            timeout 8 adb wait-for-usb-any >/dev/null 2>&1
            state=$(adb get-state 2>&1)
        fi
        ;;
    esac
    case "$state" in
    device) ;;
    # No prompt at all: Samsung's Auto Blocker drops USB commands, or the phone holds a stale authorization.
    *unauthorized*) echo "The phone didn't allow USB debugging. No prompt? Turn off Auto Blocker (Samsung: Security and privacy), or revoke USB debugging authorizations in Developer options, then replug and click again"; exit 1 ;;
    *"more than one"*) echo "More than one phone is connected"; exit 1 ;;
    *"no permissions"*) echo "No permission for the phone's USB device (udev)"; exit 1 ;;
    *) [ -n "$(usb_phones)" ] && echo "The phone isn't answering adb: unplug it and plug it back in" \
        || { [ -n "$(usb_no_debug)" ] && echo "USB debugging is off on the phone. Greyed out? Turn off Auto Blocker (Samsung: Security and privacy), then turn on USB debugging in Developer options" \
        || echo "No phone found: plug it in with USB debugging on"; }; exit 1 ;;
    esac
    echo "Starting the camera…"
    systemctl --user reset-failed "$unit" 2>/dev/null
    systemd-run --user --quiet --collect --unit="$unit" --description="Phone camera (scrcpy)" \
        scrcpy --video-source=camera --no-audio --no-window --v4l2-sink="$dev" "$@" ||
        { echo "Couldn't start scrcpy: see journalctl --user -u phone-camera"; exit 1; }
    ;;
stop) systemctl --user stop "$unit" ;;
list)
    [ "$(adb get-state 2>/dev/null)" = device ] || { echo "No phone found"; exit 1; }
    scrcpy --list-camera-sizes 2>&1
    ;;
why) journalctl --user -u "$unit" --since "@${2:-0}" -o cat --no-pager 2>/dev/null | grep -E 'ERROR|error:' | tail -n 1 ;;
*) echo "usage: $0 status|start|restart|stop|list|why" >&2; exit 2 ;;
esac
