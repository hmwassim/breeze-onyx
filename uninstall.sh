#!/usr/bin/env bash
# Reverts and removes what ./install.sh put in your home.
# For a system install, run "breeze-onyx revert" as each user and remove the package.
set -euo pipefail

NAME="Breeze-Onyx"
ID="BreezeOnyx"
P="$HOME/.local"
S="$P/share"

if [ -x "$P/bin/breeze-onyx" ]; then
    "$P/bin/breeze-onyx" revert
fi
rm -rf "${S:?}/themes/$NAME" "$S/breeze-onyx"
rm -f "$S/color-schemes/$ID.colors" "$S/qt5ct/colors/$ID.conf" "$S/qt6ct/colors/$ID.conf" \
      "$S/konsole/Breeze-Onyx.colorscheme" "$S/xfce4/terminal/colorschemes/$ID.theme" "$P/bin/breeze-onyx"
echo "==> Removed $NAME from $P."
