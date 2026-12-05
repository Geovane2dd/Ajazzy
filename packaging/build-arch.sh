#!/usr/bin/env bash
# Builds an Arch package from the committed tree (git archive HEAD). makepkg
# refuses to run as root, so run this as a normal user on Arch.
#
#   packaging/build-arch.sh 1.2.3
set -euo pipefail

VERSION="${1:?usage: build-arch.sh <version> [output-dir]}"
OUT="$(realpath -m "${2:-dist}")"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

git archive --prefix="ajazzy-$VERSION/" -o "$WORK/ajazzy-$VERSION.tar.gz" HEAD
sed "s/@VERSION@/$VERSION/" packaging/arch/PKGBUILD > "$WORK/PKGBUILD"
cp packaging/arch/ajazzy.install "$WORK/"
mkdir -p "$OUT"
(cd "$WORK" && PKGDEST="$OUT" makepkg --nodeps --force)
echo "built arch package into $OUT/"
