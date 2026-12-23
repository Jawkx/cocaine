#!/usr/bin/env bash
# package.sh: build Cocaine.app and pack it for a GitHub release, into ./build:
#
#   Cocaine.dmg    the app beside a link to Applications, to drag across
#   Cocaine.zip    the same app, for installing from Terminal
#   SHA256SUMS     checksums of both
#
# The names carry no version, so releases/latest/download/Cocaine.dmg always works.
# It only builds. To publish, after raising the version in Info.plist and package.blood:
#
#   gh release create v1.2.3 build/Cocaine.dmg build/Cocaine.zip build/SHA256SUMS
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="$REPO/build"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/disk" "$OUT"
"$REPO/build.sh" "$TMP/disk"

echo "==> Packing"
ditto -c -k --keepParent "$TMP/disk/Cocaine.app" "$OUT/Cocaine.zip"
ln -s /Applications "$TMP/disk/Applications"
hdiutil create -quiet -ov -volname Cocaine -srcfolder "$TMP/disk" -fs HFS+ -format UDZO "$OUT/Cocaine.dmg"
cd "$OUT"
shasum -a 256 Cocaine.dmg Cocaine.zip > SHA256SUMS
ls -lh Cocaine.dmg Cocaine.zip SHA256SUMS
