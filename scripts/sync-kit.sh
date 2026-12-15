#!/bin/sh
# Copies the canonical HeyGendaKit (this repository) into a sibling todelora/ios clone, unchanged.
# Usage: scripts/sync-kit.sh [../ios]   Then commit the mirror in todelora/ios.
set -eu
cd "$(dirname "$0")/.."
DEST="${1:-../ios}/HeyGendaKit"
rsync -a --delete --exclude .build --exclude .build-prod --exclude .swiftpm --exclude Package.resolved HeyGendaKit/ "$DEST/"
echo "Mirrored HeyGendaKit to $DEST ($(scripts/kit-hash.sh))"
