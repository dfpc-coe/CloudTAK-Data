#!/bin/bash

# --- Profile Handling ---
PROFILE=$1

if [[ -z "$PROFILE" ]]; then
    echo "Usage: $0 <profile>"
    echo "Example: $0 skiing (will look for skiing.yml and output skiing.pmtiles)"
    exit 1
fi

SCHEMA_FILE="./${PROFILE}.yml"
OUTPUT_FILE="./${PROFILE}.pmtiles"

# Check if the schema file actually exists
if [[ ! -f "$SCHEMA_FILE" ]]; then
    echo "❌ Error: Schema file '$SCHEMA_FILE' not found."
    exit 1
fi

# --- Configuration ---
INPUT_PBF="planet-latest.osm.pbf"

# Download PBF if missing
if [[ ! -e $INPUT_PBF ]]; then
    echo "--- Downloading OSM Planet Data ---"
    aws s3 cp --no-sign-request s3://osm-pds/planet-latest.osm.pbf .
fi

TMPDIR_FAST="/tmp/planetiler-tmp"
JAR_PATH="../planetiler/planetiler-dist/target/planetiler-dist-0.10.3-SNAPSHOT-with-deps.jar"
JAVA_MEM="-Xmx200g -XX:+UseParallelGC"

mkdir -p "$TMPDIR_FAST"

echo "--- Starting Planetiler Process ---"
echo "Profile:    $PROFILE"
echo "Schema:     $SCHEMA_FILE"
echo "Output:     $OUTPUT_FILE"
echo "Java Mem:   $JAVA_MEM"
echo "-----------------------------------"

# Option A: all on-heap
java -Xmx200g -XX:+UseParallelGC -jar "$JAR_PATH" \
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

# Check exit status
if [ $? -eq 0 ]; then
    echo "---"
    echo "✅ Planetiler completed successfully."
    echo "Output PMTiles file is: $OUTPUT_FILE"
    echo "---"
else
    echo "❌ Planetiler failed. Check the logs for errors."
    exit 1
fi
