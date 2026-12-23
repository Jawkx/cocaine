#!/usr/bin/env bash
# install.sh: build Cocaine into /Applications, add the passwordless grant, and launch it.
# To back everything out, run ./uninstall.sh.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cat <<TEXT
This will:
  1. Build Cocaine.app into /Applications.
  2. Install a passwordless sudo grant at /etc/sudoers.d/cocaine-disablesleep, so the app can
     turn lid-close sleep on and off without prompting. It allows exactly two commands:
       /usr/bin/pmset -a disablesleep 0
       /usr/bin/pmset -a disablesleep 1
  3. Launch the app. "Open at Login" stays off until you turn it on in the menu.

TEXT
read -r -p "Continue? [y/N] " reply
case "$reply" in [yY]*) ;; *) echo "Aborted."; exit 1 ;; esac

"$REPO/build.sh" /Applications
"$REPO/grant.sh" --yes
open /Applications/Cocaine.app
echo "Installed. Click the baggie in the menu bar."
