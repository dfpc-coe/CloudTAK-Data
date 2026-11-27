#!/bin/bash

# --- Configuration ---
# Set the path to your global OSM PBF file
INPUT_PBF="planet-latest.osm.pbf"

if [[ ! -e $INPUT_PBF ]]; then
    aws s3 cp --no-sign-request s3://osm-pds/planet-latest.osm.pbf .
fi

# Define RAM allocation for Java (e.g., 64GB).
# Planetiler needs significant RAM for global runs.
# Recommended: ~0.5x the input PBF size, but 128GB+ is often preferred for planet.
JAVA_MEM="-Xmx128g"

echo "--- Starting Planetiler Process ---"
echo "Input PBF: $INPUT_PBF"
echo "Java Memory: $JAVA_MEM"
echo "-----------------------------------"

java -Xmx128g -jar ../planetiler/planetiler-dist/target/planetiler-dist-*-with-deps.jar generate-custom --schema=./snapping.yml --output=./snapping.pmtiles --log-level=INFO --nodemap-type=array --max-point-buffer=0 --storage=mmap

#docker run --rm \
#    -v "$(pwd)":/data \
#    -e JAVA_TOOL_OPTIONS="$JAVA_MEM" \
#    "ghcr.io/onthegomap/planetiler:latest" \
#    generate-custom \
#    --schema=/data/schema.yml \
#    --output=/data/snapping.pmtiles \
#    --log-level=INFO

if [ $? -eq 0 ]; then
    echo "---"
    echo "✅ Planetiler completed successfully."
    echo "Output PMTiles file is: $OUTPUT_PMTILES"
    echo "---"
else
    echo "❌ Planetiler failed. Check the logs for errors."
fi
