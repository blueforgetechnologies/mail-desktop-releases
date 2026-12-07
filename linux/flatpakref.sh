#!/usr/bin/env bash
# Writes the one-click install file for Mail's channel (Blueforge-Mail.flatpakref):
# GNOME Software, Sam OS's app store, opens it and installs Blueforge Mail with its updates.
#
#   flatpak/flatpakref.sh URL PUBLIC_KEY_FILE > Blueforge-Mail.flatpakref
set -euo pipefail
URL="${1:?channel url}"
KEYFILE="${2:?public key file}"
cat <<REF
[Flatpak Ref]
Name=org.blueforgetechnologies.Mail
Branch=stable
Title=Blueforge Mail
Url=$URL
IsRuntime=false
GPGKey=$(base64 -w0 "$KEYFILE")
RuntimeRepo=https://dl.flathub.org/repo/flathub.flatpakrepo
SuggestRemoteName=blueforge-mail
Homepage=https://helm.blueforgetechnologies.org/mail/
Comment=Every inbox in its own window, with alerts for mail that needs you
Icon=https://helm.blueforgetechnologies.org/mail/icon-512.png
REF
