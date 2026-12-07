#!/usr/bin/env bash
# Adds one Blueforge Mail build to Mail's signed channel: the OSTree repository that Flatpak
# (GNOME Software, the "flatpak" command and Mail itself) reads its updates from.
#
#   flatpak/channel.sh BUNDLE REPO KEY_ID GPG_HOME
#
# BUNDLE   the checked build (Blueforge-Mail-<version>.flatpak, from mail-desktop-linux.yml)
# REPO     the channel folder; created when missing, else the new version is added on top of
#          what is there (the last 5 versions are kept, with small "only what changed"
#          downloads from the one before)
# KEY_ID   the signing key (its private half is in GPG_HOME)
#
# The same script runs in two places and must stay identical in both (the Iris road):
#   - mail (private): the Linux check builds a local test channel with a throwaway key and
#     installs and updates Mail from it;
#   - mail-desktop-releases (public): linux-channel.yml publishes the real channel on GitHub
#     Pages with Mail's signing key. tools/publish.sh linux compares them.
set -euo pipefail

BUNDLE="${1:?bundle}"
REPO="${2:?channel folder}"
KEY="${3:?key id}"
GPG_HOME="${4:?gpg home}"
APP=org.blueforgetechnologies.Mail
REF="app/$APP/x86_64/stable"

[ -f "$BUNDLE" ] || { echo "no bundle at $BUNDLE"; exit 1; }
if [ ! -f "$REPO/config" ]; then
  mkdir -p "$REPO"
  ostree init --mode=archive-z2 --repo="$REPO"
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
ostree init --mode=archive-z2 --repo="$tmp/import"
flatpak build-import-bundle --no-update-summary "$tmp/import" "$BUNDLE"
src_ref=$(ostree refs --repo="$tmp/import" | grep -E "^app/$APP/x86_64/" | head -1)
[ -n "$src_ref" ] || { echo "the bundle holds no Blueforge Mail app"; exit 1; }

# A new signed commit on the channel's "stable" branch, on top of the last one.
flatpak build-commit-from \
  --src-repo="$tmp/import" --src-ref="$src_ref" \
  --gpg-sign="$KEY" --gpg-homedir="$GPG_HOME" \
  --update-appstream --no-update-summary \
  "$REPO" "$REF"

flatpak build-update-repo \
  --gpg-sign="$KEY" --gpg-homedir="$GPG_HOME" \
  --title="Blueforge Mail" --default-branch=stable \
  --generate-static-deltas --prune --prune-depth=5 \
  "$REPO"

echo "channel now at $(ostree rev-parse --repo="$REPO" "$REF")"
ostree log --repo="$REPO" "$REF" | grep -E '^(commit|Date)' | head -10
