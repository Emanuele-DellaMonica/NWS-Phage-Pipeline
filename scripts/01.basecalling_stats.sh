#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/../config.sh"

eval "$(conda shell.bash hook)"
conda activate "$NANOSTAT_ENV"

mkdir -p "$QC_DIR"

find "$RAW_FASTQ_DIR" -type f \
    \( -iname "*.fastq" -o -iname "*.fastq.gz" \) | while read -r FILE
do
    BASENAME=$(basename "$FILE")
    BASENAME_NO_EXT="${BASENAME%%.*}"

    OUTPUT_FILE="$QC_DIR/${BASENAME_NO_EXT}_nanostats.txt"

    if [ -f "$OUTPUT_FILE" ]; then
        echo "NanoStat già eseguito per $BASENAME_NO_EXT, salto."
        continue
    fi

    NanoStat --fastq "$FILE" -n "$OUTPUT_FILE"
done

find "$QC_DIR" \
    -type f \
    -name "*_nanostats.txt" \
    ! -name "sum_nanostats.txt" \
    -exec cat {} + > "$QC_DIR/sum_nanostats.txt"
