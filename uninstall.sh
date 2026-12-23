#!/usr/bin/env bash
# uninstall.sh: restore normal sleep, then remove the app and its passwordless grant.
set -uo pipefail   # not -e: attempt every step even if one has nothing to do

APP="/Applications/Cocaine.app"
SUDOERS_DST="/etc/sudoers.d/cocaine-disablesleep"

# Before removing the grant that allows it. A reboot would reset this too.
echo "==> Restoring normal sleep"
sudo -n /usr/bin/pmset -a disablesleep 0 2>/dev/null || sudo /usr/bin/pmset -a disablesleep 0

echo "==> Quitting and removing $APP"
osascript -e 'if application "Cocaine" is running then quit app "Cocaine"' 2>/dev/null
rm -rf "$APP"

echo "==> Removing the grant (you may be asked for your password)"
sudo rm -f "$SUDOERS_DST"

# Prove it: without a grant, sudo -n must now refuse.
sudo -k
if sudo -n /usr/bin/pmset -a disablesleep 0 2>/dev/null; then
  echo "pmset still runs without a password, so another rule in /etc/sudoers.d allows it (Sleepless installs one)."
else
  echo "Revoked: pmset needs a password again."
fi
echo "The saved battery floor can be cleared with: defaults delete com.jawkx.Cocaine"
