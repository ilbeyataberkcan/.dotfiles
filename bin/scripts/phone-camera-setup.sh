#!/usr/bin/env sh
# One-time system setup for the dashboard's phone camera: load v4l2loopback at boot as a camera labelled
# "Phone Camera". exclusive_caps=1 makes apps list it only while scrcpy is streaming into it.
set -eu

printf 'v4l2loopback\n' | sudo tee /etc/modules-load.d/v4l2loopback.conf >/dev/null
printf 'options v4l2loopback exclusive_caps=1 card_label="Phone Camera"\n' | sudo tee /etc/modprobe.d/v4l2loopback.conf >/dev/null

if grep -qx 'Phone Camera' /sys/class/video4linux/video*/name 2>/dev/null; then
    exit 0
fi
# Loaded earlier with other options (the old zsh helper): reload it, unless an app still holds it open.
if lsmod | grep -q '^v4l2loopback '; then
    sudo modprobe -r v4l2loopback || { echo "v4l2loopback is in use; it takes the new label after a reboot." >&2; exit 0; }
fi
sudo modprobe v4l2loopback
