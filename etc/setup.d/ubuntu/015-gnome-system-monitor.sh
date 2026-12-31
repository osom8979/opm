#!/usr/bin/env bash

if [[ $(id -u) -ne 0 ]]; then
    echo "Please run as root" 1>&2
    exit 1
fi

if ! command -v apt-get &> /dev/null; then
    echo "Not found apt-get command" 1>&2
    exit 1
fi

PACKAGES=(
    # Required by the 'system-monitor-next' GNOME Shell extension.
    # https://github.com/mgalgs/gnome-shell-system-monitor-next-applet
    gir1.2-gtop-2.0
)

apt-get -y install "${PACKAGES[@]}"
