#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/../config.sh"

eval "$(conda shell.bash hook)"
conda activate "$GENOMAD_ENV"

mkdir -p "$GENOMAD_DIR"

find "$MEDAKA_DIR" -type f -iname "*consensus.fasta" | while read -r FILE
do
    SUBDIR_NAME=$(basename "$(dirname "$FILE")")

    OUTPUT_SUBDIR="$GENOMAD_DIR/$SUBDIR_NAME"

    if [ -d "$OUTPUT_SUBDIR" ]; then
        echo "geNomad già completato per $SUBDIR_NAME, salto."
        continue
    fi

    echo "Analizzo $SUBDIR_NAME..."

    genomad end-to-end "$FILE" "$OUTPUT_SUBDIR" "$GENOMAD_DB"
done

echo "geNomad completato."
