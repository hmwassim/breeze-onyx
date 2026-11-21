#!/usr/bin/env bash
# Builds Breeze Onyx from ./palette and installs it.
#   ./install.sh               into your home, then apply
#   ./install.sh --no-apply    into your home only
#   ./install.sh --prefix DIR  into DIR (e.g. /usr, under $DESTDIR), nothing applied
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NAME="Breeze-Onyx"
ID="BreezeOnyx"
PREFIX="$HOME/.local"
APPLY=1

case "${1:-}" in
    --no-apply) APPLY=0 ;;
    --prefix) [ -n "${2:-}" ] || { echo "usage: $0 --prefix DIR" >&2; exit 1; }
              PREFIX="$2"; APPLY=0 ;;
    "") ;;
    *) echo "usage: $0 [--no-apply | --prefix DIR]" >&2; exit 1 ;;
esac
DEST="${DESTDIR:-}$PREFIX"

# shellcheck source=palette
. "$ROOT/palette"
mapfile -t TOKENS < <(grep -v '^\s*#' "$ROOT/palette" | grep -oE '[A-Z][A-Z_0-9]*=' | tr -d =)

render() { # render <in> <out>
    local args=() t hex
    for t in "${TOKENS[@]}"; do
        hex="${!t}"
        args+=(-e "s/%%${t}%%/$hex/g")
        args+=(-e "s/%%${t}_RGB%%/$((16#${hex:0:2})),$((16#${hex:2:2})),$((16#${hex:4:2}))/g")
    done
    sed "${args[@]}" "$1" > "$2"
}

BUILD="$(mktemp -d)"
trap 'rm -rf "$BUILD"' EXIT

echo "==> Building"
cp -r "$ROOT/src/gtk" "$BUILD/$NAME"
for f in gtk-2.0/gtkrc gtk-3.0/gtk.css gtk-4.0/gtk.css; do
    render "$BUILD/$NAME/$f.in" "$BUILD/$NAME/$f"
    rm "$BUILD/$NAME/$f.in"
done
cat > "$BUILD/$NAME/index.theme" <<EOT
[Desktop Entry]
Type=X-GNOME-Metatheme
Name=$NAME
Comment=Breeze with a neutral dark palette

[X-GNOME-Metatheme]
GtkTheme=$NAME
EOT
render "$ROOT/src/colors/$ID.colors.in" "$BUILD/$ID.colors"
render "$ROOT/src/qt/$ID.conf.in" "$BUILD/$ID.conf"
render "$ROOT/src/libadwaita/breeze-onyx.css.in" "$BUILD/libadwaita.css"
for f in Breeze-Onyx.colorscheme breeze-onyx.palette BreezeOnyx.theme; do
    render "$ROOT/src/terminal/$f.in" "$BUILD/$f"
done

echo "==> Installing into $DEST"
S="$DEST/share"
mkdir -p "$S/themes" "$S/color-schemes" "$S/qt5ct/colors" "$S/qt6ct/colors" "$S/konsole" \
         "$S/xfce4/terminal/colorschemes" "$S/breeze-onyx" "$DEST/bin"
rm -rf "${S:?}/themes/$NAME"
cp -r "$BUILD/$NAME" "$S/themes/$NAME"
chmod -R u=rwX,go=rX "$S/themes/$NAME"
install -m644 "$BUILD/$ID.colors" "$S/color-schemes/"
install -m644 "$BUILD/$ID.conf" "$S/qt5ct/colors/"
install -m644 "$BUILD/$ID.conf" "$S/qt6ct/colors/"
install -m644 "$BUILD/Breeze-Onyx.colorscheme" "$S/konsole/"
install -m644 "$BUILD/BreezeOnyx.theme" "$S/xfce4/terminal/colorschemes/"
install -m644 "$BUILD/libadwaita.css" "$BUILD/breeze-onyx.palette" "$ROOT/palette" "$S/breeze-onyx/"
install -m755 "$ROOT/breeze-onyx" "$DEST/bin/"

if [ "$APPLY" = 1 ]; then
    "$DEST/bin/breeze-onyx" apply
elif [ -z "${DESTDIR:-}" ]; then
    echo "==> Installed. Each user turns it on with: $PREFIX/bin/breeze-onyx apply"
fi
