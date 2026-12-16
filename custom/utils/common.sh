#!/bin/bash

CUSTOM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

INPUT_PBF="${INPUT_PBF:-planet-latest.osm.pbf}"
PLANET_URL="${PLANET_URL:-https://osm-pds.s3.amazonaws.com/planet-latest.osm.pbf}"
PROGRESS_INTERVAL="${PROGRESS_INTERVAL:-30}"

download_pbf() {
    local partial="$INPUT_PBF.new"
    local total size pid

    echo "--- Downloading OSM Planet Data ---"

    total="$(curl -fsSIL "$PLANET_URL" | tr -d '\r' | awk 'tolower($1) == "content-length:" { print $2 }' | tail -n 1)"

    curl -fsSL --retry 10 --retry-all-errors -o "$partial" "$PLANET_URL" &
    pid=$!

    while sleep "$PROGRESS_INTERVAL" && kill -0 "$pid" 2>/dev/null; do
        size="$(stat -c %s "$partial" 2>/dev/null || echo 0)"
        if [[ "${total:-0}" -gt 0 ]]; then
            echo "Downloaded $((size / 1000000)) of $((total / 1000000)) MB ($((size * 100 / total))%)"
        else
            echo "Downloaded $((size / 1000000)) MB"
        fi
    done

    if ! wait "$pid"; then
        echo "❌ Planet download failed."
        exit 1
    fi

    mv "$partial" "$INPUT_PBF" || exit 1
}

ensure_pbf() {
    if [[ ! -e "$INPUT_PBF" ]]; then
        download_pbf
    fi
}

rotate_output() {
    local output=$1

    if [[ -e "$output" ]]; then
        mv "$output" "${output%.pmtiles}.prev.pmtiles" || exit 1
    fi
}

print_header() {
    echo "--- Starting Planetiler Process ---"
    while [[ $# -gt 1 ]]; do
        printf '%-12s%s\n' "$1:" "$2"
        shift 2
    done
    echo "-----------------------------------"
}

report_status() {
    local status=$1
    local output=$2

    if [[ $status -eq 0 ]]; then
        echo "---"
        echo "✅ Planetiler completed successfully."
        echo "Output PMTiles file is: $output"
        echo "---"
    else
        echo "❌ Planetiler failed. Check the logs for errors."
        exit 1
    fi
}
