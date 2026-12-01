#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/../config.sh"

eval "$(conda shell.bash hook)"
conda activate "$FLYE_ENV"

mkdir -p "$FLYE_DIR"

find "$RAW_FASTQ_DIR" -type f -iname "*.fastq" | while read -r FILE
do
    BASENAME=$(basename "$FILE")
    SAMPLE="${BASENAME%%.fastq}"

    if [ -f "$FLYE_DIR/$SAMPLE/assembly.fasta" ]; then
        echo "Flye già completato per $SAMPLE, salto."
        continue
    fi

    flye \
        --nano-hq "$FILE" \
        --out-dir "$FLYE_DIR/$SAMPLE" \
        --genome-size "$GENOME_SIZE" \
        --meta \
        --threads "$THREADS"
done
