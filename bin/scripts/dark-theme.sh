#!/usr/bin/env sh
# Persist the dark preference in dconf; xdg-desktop-portal-gtk reports it to
# Electron, Chromium, Firefox and libadwaita apps.
set -eu

if ! command -v gsettings >/dev/null 2>&1; then
    printf 'dark-theme: gsettings not found, skipping\n' >&2
    exit 0
fi

gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
