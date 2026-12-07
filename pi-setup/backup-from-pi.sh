#!/bin/bash
# Run from your PC (Git Bash), not the Pi. Copies the files that git can't hold
# (they contain keys) into ~/sonos-display-backup/. Re-run after changing any of them.
#
#   bash pi-setup/backup-from-pi.sh
#
# To restore onto a rebuilt Pi, see "Restoring from backup" in pi-setup/README.md.

set -euo pipefail

PI="${PI:-pi@192.168.68.61}"   # the IP, not sonos-display.local: .local often fails to resolve on the PC
KEY="$HOME/.ssh/id_ed25519_sonos"   # the PC's key for the Pi (pi-setup/files/authorized_keys)
SCP=(scp -q -o BatchMode=yes -o ConnectTimeout=10)
[[ -f "$KEY" ]] && SCP+=(-i "$KEY")
DEST="$HOME/sonos-display-backup"
mkdir -p "$DEST"

# Files that may rightly not exist on the Pi (see the README's table): skipped quietly when missing.
#   siriusxm-login.json: only if SiriusXM song data is set up.
#   multi-sport-settings.json: only once a Chicago team toggle was changed (skylight uses defaults without it).
OPTIONAL=" node-sonos-http-api/siriusxm-login.json skylight/multi-sport-settings.json "

for f in \
  music-screen-api/sonos_settings.py \
  node-sonos-http-api/siriusxm-login.json \
  skylight/secrets.json \
  skylight/immich-settings.json \
  skylight/multi-sport-settings.json \
  skylight/prompts.json; do
  mkdir -p "$DEST/$(dirname "$f")"
  if [[ "$OPTIONAL" == *" $f "* ]]; then
    if "${SCP[@]}" "$PI:$f" "$DEST/$f" 2>/dev/null; then echo "saved  $f"; else echo "none   $f (optional, not on the Pi)"; fi
  elif "${SCP[@]}" "$PI:$f" "$DEST/$f"; then echo "saved  $f"; else echo "MISSING $f"; fi
done

echo "Backup in $DEST ($(date +%Y-%m-%d))"
