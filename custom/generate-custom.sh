#!/bin/bash

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

source ./utils/common.sh
source ./utils/planetiler.sh

PROFILE=$1

if [[ -z "$PROFILE" ]]; then
    echo "Usage: $0 <profile>"
    echo "Example: $0 skiing (will look for skiing.yml and output skiing.pmtiles)"
    exit 1
fi

SCHEMA_FILE="./${PROFILE}.yml"
OUTPUT_FILE="./${PROFILE}.pmtiles"

if [[ ! -f "$SCHEMA_FILE" ]]; then
    echo "❌ Error: Schema file '$SCHEMA_FILE' not found."
    exit 1
fi

TMPDIR_FAST="/tmp/planetiler-tmp"
JAVA_MEM="-Xmx200g -XX:+UseParallelGC"

ensure_planetiler
ensure_pbf

mkdir -p "$TMPDIR_FAST"

print_header \
    "Profile" "$PROFILE" \
    "Schema" "$SCHEMA_FILE" \
    "Output" "$OUTPUT_FILE" \
    "Java Mem" "$JAVA_MEM"

java $JAVA_MEM -jar "$JAR_PATH" \
    generate-custom \
    --schema="$SCHEMA_FILE" \
    --osm-path="$INPUT_PBF" \
    --output="$OUTPUT_FILE" \
    --threads=32 \
    --nodemap-type=array \
    --nodemap-storage=ram \
    --storage=ram \
    --tmpdir="$TMPDIR_FAST" \
    --force \
    --log-level=INFO

report_status $? "$OUTPUT_FILE"
