#!/usr/bin/env bash
# Builds the files to upload to the openSUSE Build Service from the committed
# tree: .dsc (Debian, Ubuntu), ajazzy.spec (openSUSE), PKGBUILD (Arch) and the
# source tarball they share. Needs dpkg-source (package dpkg-dev).
# The version comes from the newest v* tag.
#
#   packaging/build-obs.sh [output-dir]
set -euo pipefail

OUT="$(realpath -m "${1:-dist/obs}")"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

TAG="$(git tag -l 'v*' --sort=-v:refname | head -n1)"
[ -n "$TAG" ] || { echo "no v* tag found (git fetch --tags)" >&2; exit 1; }
VERSION="${TAG#v}"
AFTER="$(git rev-list --count "$TAG..HEAD")"
[ "$AFTER" -eq 0 ] || VERSION="$VERSION+$AFTER.g$(git rev-parse --short HEAD)"

SRC="$WORK/ajazzy-$VERSION"
mkdir -p "$SRC"
git archive HEAD | tar -x -C "$SRC"
cp -r "$SRC/packaging/debian" "$SRC/debian"
chmod +x "$SRC/debian/rules"
mkdir -p "$SRC/debian/source"
echo "3.0 (native)" > "$SRC/debian/source/format"
cat > "$SRC/debian/changelog" <<LOG
ajazzy ($VERSION) unstable; urgency=medium

  * Release $VERSION. See https://github.com/Geovane2dd/Ajazzy/releases

 -- Geovane2dd <87013843+Geovane2dd@users.noreply.github.com>  $(git log -1 --format=%cD)
LOG

rm -rf "$OUT"
mkdir -p "$OUT"
(cd "$OUT" && dpkg-source -b "$SRC" >/dev/null)
SHA="$(sha256sum "$OUT/ajazzy_$VERSION.tar.xz" | cut -d' ' -f1)"
sed "s/@VERSION@/$VERSION/" packaging/obs/ajazzy.spec > "$OUT/ajazzy.spec"
sed "s/@VERSION@/$VERSION/; s/@SHA256@/$SHA/" packaging/obs/PKGBUILD > "$OUT/PKGBUILD"
cp packaging/arch/ajazzy.install "$OUT/"
ls "$OUT"
