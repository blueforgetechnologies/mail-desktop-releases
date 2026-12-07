#!/usr/bin/env bash
# Reads Mail's channel back the way an installed Blueforge Mail does: the channel's list must
# be signed by the Mail key, and so must the newest Mail in it, which must be WANT.
#
#   linux/readback.sh NAME URL WANT [TRIES]
#
# URL may be file:///... (before going live), the GitHub Pages address, or Mail's own
# forward (https://helm.blueforgetechnologies.org/mail/desktop/linux/repo/). TRIES (10 s
# apart, default 1) covers the web's caches after going live.
set -euo pipefail
NAME="${1:?name}"
URL="${2:?url}"
WANT="${3:?commit}"
TRIES="${4:-1}"
REF=app/org.blueforgetechnologies.Mail/x86_64/stable
KEY="$(dirname "$0")/mail-linux-channel.gpg"

got=
for i in $(seq 1 "$TRIES"); do
  dir=$(mktemp -d)
  ostree init --mode=archive-z2 --repo="$dir"
  ostree remote add --repo="$dir" --set=gpg-verify=true --set=gpg-verify-summary=true \
    --gpg-import="$KEY" live "$URL" >/dev/null
  if ostree pull --repo="$dir" --commit-metadata-only live "$REF" >"$dir.log" 2>&1; then
    got=$(ostree rev-parse --repo="$dir" "live:$REF")
  else
    got="(refused: $(tail -1 "$dir.log"))"
  fi
  rm -rf "$dir" "$dir.log"
  if [ "$got" = "$WANT" ]; then
    echo "$NAME: Blueforge Mail $got, list and version signed by the Mail key"
    exit 0
  fi
  if [ "$i" -lt "$TRIES" ]; then sleep 10; fi
done
echo "$NAME: wanted $WANT, got ${got:-nothing}"
exit 1
