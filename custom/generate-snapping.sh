#!/bin/bash

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

source ./utils/common.sh
source ./utils/planetiler.sh

OUTPUT_FILE="./snapping.pmtiles"

# Planetiler needs significant RAM for global runs.
# Recommended: ~0.5x the input PBF size, but 128GB+ is often preferred for planet.
JAVA_MEM="-Xmx128g"

ensure_planetiler
ensure_pbf
rotate_output "$OUTPUT_FILE"

print_header \
    "Input PBF" "$INPUT_PBF" \
    "Output" "$OUTPUT_FILE" \
    "Java Mem" "$JAVA_MEM"

java $JAVA_MEM -jar "$JAR_PATH" \
    generate-custom \
    --schema=./snapping.yml \
    --output="$OUTPUT_FILE" \
    --nodemap-type=array \
    --max-point-buffer=0 \
    --storage=mmap

report_status $? "$OUTPUT_FILE"
