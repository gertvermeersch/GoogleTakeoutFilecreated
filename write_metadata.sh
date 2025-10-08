#!/bin/bash

# Enable recursive globbing and null-safe matches
shopt -s globstar nullglob

# Set base directory (default: current directory)
BASEDIR="${1:-.}"

# Ensure path is absolute
BASEDIR="$(realpath "$BASEDIR")"

echo "Processing JSON files in: $BASEDIR"
echo

# Loop through all *.supplemental-metadata.json files recursively
for json in "$BASEDIR"/**/*.supplemental-metadata.json; do
    echo "📄 Found: $json"

    # Extract timestamp using jq
    ts=$(jq -r '.photoTakenTime.timestamp' "$json")

    # Skip if timestamp is invalid
    [[ "$ts" =~ ^[0-9]+$ ]] || { echo "❌ Skipping (no timestamp)"; continue; }

    echo "🕒 Timestamp: $ts"

    # Convert to EXIF date format
    datetime=$(date -d @"$ts" +"%Y:%m:%d %H:%M:%S")

    # Get matching media file (remove suffix)
    base="${json%.supplemental-metadata.json}"

    if [[ -f "$base" ]]; then
        echo "✅ Setting time on: $base → $datetime"
        exiftool \
          "-FileCreateDate=$datetime" \
          "-FileModifyDate=$datetime" \
          -overwrite_original \
          "$base"
    else
        echo "⚠️  No matching media file for: $base"
    fi

    echo
done
