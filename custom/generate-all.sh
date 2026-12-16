#!/bin/bash

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

source ./utils/common.sh

MAPS="${MAPS:-skiing snapping openmaptiles}"

if [[ ! -d "$PUBLISH_DIR" ]]; then
    echo "❌ PUBLISH_DIR must be an existing directory."
    exit 1
fi

log() {
    echo "=== $(date -u '+%F %T') UTC $*"
}

log "downloading planet"
download_pbf

for map in $MAPS; do
    log "building $map"

    case "$map" in
        openmaptiles) ./generate-basemap.sh ;;
        snapping)     ./generate-snapping.sh ;;
        *)            ./generate-custom.sh "$map" ;;
    esac || exit 1

    cp "$map.pmtiles" "$PUBLISH_DIR/$map.pmtiles.new" \
        && mv "$PUBLISH_DIR/$map.pmtiles.new" "$PUBLISH_DIR/$map.pmtiles" \
        || exit 1

    log "published $map"
done
