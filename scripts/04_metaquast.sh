#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/../config.sh"

eval "$(conda shell.bash hook)"
conda activate "$QUAST_ENV"

mkdir -p "$QUAST_DIR"

find "$MEDAKA_DIR" -type f -iname "*consensus.fasta" | while read -r FILE
do
    SUBDIR_NAME=$(basename "$(dirname "$FILE")")

    OUTPUT_SUBDIR="$QUAST_DIR/$SUBDIR_NAME"

    if [ -f "$OUTPUT_SUBDIR/report.html" ]; then
        echo "MetaQUAST già completato per $SUBDIR_NAME, salto."
        continue
    fi

    echo "Analizzo $SUBDIR_NAME..."

    mkdir -p "$OUTPUT_SUBDIR"

    metaquast.py "$FILE" \
        --threads "$THREADS" \
        -o "$OUTPUT_SUBDIR"
done

echo "MetaQUAST completato."
