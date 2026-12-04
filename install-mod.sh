#!/bin/sh
# Copy the mod into the Herdr app's home (default: ~/.config/herdr-app).
set -eu
cd "$(dirname "$0")"
HOME_DIR="${HERDR_APP_HOME:-$HOME/.config/herdr-app}"
mkdir -p "$HOME_DIR/mods/herdr-notifier"
cp mod/main.js mod/mod.json "$HOME_DIR/mods/herdr-notifier/"
echo "installed: $HOME_DIR/mods/herdr-notifier"
echo 'Next: add "toast": "herdr-notifier" to your layout (see README).'
