#!/usr/bin/env bash
# Builds a source RPM of the committed tree, with the version taken from the
# newest v* tag. Commits after that tag get a "^<count>.g<hash>" suffix.
#
#   packaging/build-srpm.sh [output-dir]
set -euo pipefail

OUT="$(realpath -m "${1:-dist}")"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
git config --global --get-all safe.directory 2>/dev/null | grep -qxF "$PWD" ||
    git config --global --add safe.directory "$PWD"

TAG="$(git tag -l 'v*' --sort=-v:refname | head -n1)"
[ -n "$TAG" ] || { echo "no v* tag found (fetch the tags)" >&2; exit 1; }
VERSION="${TAG#v}"
AFTER="$(git rev-list --count "$TAG..HEAD")"
[ "$AFTER" -eq 0 ] || VERSION="$VERSION^$AFTER.g$(git rev-parse --short HEAD)"

git archive --prefix="ajazzy-$VERSION/" -o "$WORK/ajazzy-$VERSION.tar.gz" HEAD
sed "s/%{_version}/$VERSION/" packaging/rpm/ajazzy.spec > "$WORK/ajazzy.spec"
mkdir -p "$OUT"
rpmbuild --define "_sourcedir $WORK" --define "_srcrpmdir $OUT" -bs "$WORK/ajazzy.spec"
