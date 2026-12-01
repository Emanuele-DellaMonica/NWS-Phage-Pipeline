#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/../config.sh"

eval "$(conda shell.bash hook)"
conda activate "$MEDAKA_ENV"

mkdir -p "$MEDAKA_DIR"

find "$FLYE_DIR" -type f -iname "assembly.fasta" | while read -r FILE
do
    SUBDIR_NAME=$(basename "$(dirname "$FILE")")

    TRIM_FILE="$RAW_FASTQ_DIR/${SUBDIR_NAME}.fastq"

    if [[ ! -f "$TRIM_FILE" ]]; then
        echo "WARNING: FASTQ non trovato: $TRIM_FILE"
        continue
    fi

    OUTPUT_SUBDIR="$MEDAKA_DIR/${SUBDIR_NAME}"

    if [ -f "$OUTPUT_SUBDIR/consensus.fasta" ]; then
        echo "Medaka già completato per $SUBDIR_NAME, salto."
        continue
    fi

    echo "Polishing $SUBDIR_NAME..."

    mkdir -p "$OUTPUT_SUBDIR"

    medaka_consensus \
        -i "$TRIM_FILE" \
        -d "$FILE" \
        -o "$OUTPUT_SUBDIR" \
        -t "$THREADS" \
        -m r941_min_sup_g507
done

echo "Medaka polishing completato."
