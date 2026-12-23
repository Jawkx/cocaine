#!/usr/bin/env bash
# build.sh: compile Cocaine.app with the Blood toolchain and the Command Line Tools.
#
#   ./build.sh                  build into ./build/Cocaine.app
#   ./build.sh /Applications    build straight into /Applications
#   ./build.sh --render         redraw assets/ first (needs a GUI session; opens the menu briefly)
#
# It never touches sudo, sleep settings or the menu bar. install.sh does that.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_NAME="Cocaine"
DEST="$REPO/build"
RENDER=0
for arg in "$@"; do
  case "$arg" in
    --render) RENDER=1 ;;
    -*) echo "error: unknown option $arg" >&2; exit 2 ;;
    *) DEST="$arg" ;;
  esac
done

BLOOD="${BLOOD:-$(command -v blood || true)}"
[ -n "$BLOOD" ] || BLOOD="$HOME/.blood/bin/blood"
[ -x "$BLOOD" ] || { echo "error: blood not found. Install it from https://blood-lang.org, or set BLOOD=/path/to/blood" >&2; exit 1; }

cd "$REPO"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [ "$RENDER" = "1" ]; then
  echo "==> Rendering assets"
  "$BLOOD" build cocaine.render.main -o "$TMP/render"
  "$TMP/render" "$TMP/art"
  iconutil -c icns "$TMP/art/$APP_NAME.iconset" -o "assets/$APP_NAME.icns"
  cp "$TMP/art/$APP_NAME.iconset/icon_512x512.png" assets/icon.png
  cp "$TMP/art/"bag-{off,on,battery}.png assets/
  # A menu is only photographed while it is open, which a stray click or a locked screen prevents.
  for shot in menu-on-dark menu-off-light; do
    cp "$TMP/art/$shot.png" assets/ 2>/dev/null || echo "warning: kept the old assets/$shot.png; the menu closed too early" >&2
  done
fi

echo "==> Compiling"
"$BLOOD" build cocaine.main -o "$TMP/$APP_NAME"

echo "==> Assembling $DEST/$APP_NAME.app"
APP="$DEST/$APP_NAME.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Info.plist "$APP/Contents/Info.plist"
cp "$TMP/$APP_NAME" "$APP/Contents/MacOS/$APP_NAME"
cp "assets/$APP_NAME.icns" grant.sh uninstall.sh "$APP/Contents/Resources/"
chmod +x "$APP/Contents/MacOS/$APP_NAME" "$APP/Contents/Resources/"*.sh

codesign --force --sign - "$APP"
codesign --verify --strict "$APP"
echo "Built $APP"
