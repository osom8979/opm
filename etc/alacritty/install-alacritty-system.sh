#!/usr/bin/env bash

CURRENT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" || exit; pwd)

ALACRITTY_DEST="/usr/local/bin/alacritty"

# sudo resets PATH, so the cargo binary must be looked up as the normal user.
if [[ $(id -u) -eq 0 ]]; then
    echo "Please run as a normal user (sudo is called internally)" 1>&2
    exit 1
fi

# Skip the installed copy so that re-running picks up the updated cargo binary.
ALACRITTY_SRC=$(type -aP alacritty | grep -vxF "$ALACRITTY_DEST" | head -n 1)

if [[ -z "$ALACRITTY_SRC" ]]; then
    echo "Not found alacritty command (run install-alacritty-cargo.sh first)" 1>&2
    exit 1
fi

echo "Install: $ALACRITTY_SRC -> $ALACRITTY_DEST"

read -r -p "Do you really want to install? [y/N] " ANSWER
if [[ ! "$ANSWER" =~ ^[Yy]([Ee][Ss])?$ ]]; then
    echo "Canceled" 1>&2
    exit 1
fi

sudo install -o root -g root -m 755 "$ALACRITTY_SRC" "$ALACRITTY_DEST" || exit 1
sudo "$CURRENT_DIR/install-desktop-entry.sh" || exit 1

"$ALACRITTY_DEST" --version
