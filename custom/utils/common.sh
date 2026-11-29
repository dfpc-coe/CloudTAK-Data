#!/bin/bash

CUSTOM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

INPUT_PBF="${INPUT_PBF:-planet-latest.osm.pbf}"

ensure_pbf() {
    if [[ ! -e "$INPUT_PBF" ]]; then
        echo "--- Downloading OSM Planet Data ---"
        aws s3 cp --no-sign-request s3://osm-pds/planet-latest.osm.pbf "$INPUT_PBF" || exit 1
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
