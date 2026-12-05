#!/usr/bin/env bash
# Builds an AppImage of the GUI from binaries already compiled in this checkout
# (run `make` first). Downloads linuxdeploy and its GTK plugin from GitHub.
#
#   packaging/build-appimage.sh 1.2.3
set -euo pipefail

VERSION="${1:?usage: build-appimage.sh <version> [output-dir]}"
OUT="$(realpath -m "${2:-dist}")"
ARCH="$(uname -m)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
APP="$WORK/AppDir"

install -Dm755 ajazzy-gui "$APP/usr/bin/ajazzy-gui"
install -Dm755 ajazzyctl "$APP/usr/bin/ajazzyctl"
install -Dm644 locale/pt_BR/LC_MESSAGES/ajazzy.mo "$APP/usr/share/locale/pt_BR/LC_MESSAGES/ajazzy.mo"
install -d "$APP/usr/share/ajazzy/images"
install -m644 gui/images/*.png "$APP/usr/share/ajazzy/images/"

# not every desktop ships the symbolic icons the interface uses
mkdir -p "$APP/usr/share/icons"
cp -r /usr/share/icons/Adwaita "$APP/usr/share/icons/"

curl -fsSL -o "$WORK/linuxdeploy" \
    "https://github.com/linuxdeploy/linuxdeploy/releases/download/continuous/linuxdeploy-$ARCH.AppImage"
curl -fsSL -o "$WORK/linuxdeploy-plugin-gtk.sh" \
    "https://raw.githubusercontent.com/linuxdeploy/linuxdeploy-plugin-gtk/master/linuxdeploy-plugin-gtk.sh"
chmod +x "$WORK/linuxdeploy" "$WORK/linuxdeploy-plugin-gtk.sh"

export APPIMAGE_EXTRACT_AND_RUN=1 DEPLOY_GTK_VERSION=4 PATH="$WORK:$PATH"
"$WORK/linuxdeploy" --appdir "$APP" --plugin gtk \
    --executable "$APP/usr/bin/ajazzy-gui" \
    --desktop-file gui/io.github.geovane2dd.Ajazzy.desktop \
    --icon-file gui/icons/io.github.geovane2dd.Ajazzy.svg
# libadwaita handles theming itself, and the app runs natively on Wayland
sed -i '/GTK_THEME/d; /GDK_BACKEND/d' "$APP/apprun-hooks/linuxdeploy-plugin-gtk.sh"
# the app plays no media; this module would need GStreamer from the host
rm -rf "$APP"/usr/lib*/gtk-4.0/4.0.0/media
mkdir -p "$OUT"
LDAI_OUTPUT="$OUT/Ajazzy-$VERSION-$ARCH.AppImage" OUTPUT="$OUT/Ajazzy-$VERSION-$ARCH.AppImage" \
    "$WORK/linuxdeploy" --appdir "$APP" --output appimage
echo "built $OUT/Ajazzy-$VERSION-$ARCH.AppImage"
