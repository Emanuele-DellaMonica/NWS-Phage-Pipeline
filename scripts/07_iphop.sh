#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/../config.sh"

#
# Check database
#

if [ ! -d "$IPHOP_DB" ]; then
    echo "Database iPHoP non trovato: $IPHOP_DB"
    echo "Step iPHoP saltato."
    exit 0
fi

eval "$(conda shell.bash hook)"
conda activate "$IPHOP_ENV"

mkdir -p "$IPHOP_DIR"

find "$GENOMAD_DIR" -type f -name "consensus_virus.fna" | while read -r FILE
do
    SAMPLE=$(basename "$(dirname "$(dirname "$FILE")")")

    OUTPUT_SUBDIR="$IPHOP_DIR/$SAMPLE"

    #
    # Check completamento campione
    #

    if [ -d "$OUTPUT_SUBDIR" ]; then
        echo "iPHoP già completato per $SAMPLE, salto."
        continue
    fi

    mkdir -p "$OUTPUT_SUBDIR"

    echo "Analizzo $SAMPLE..."

    cp "$FILE" "$OUTPUT_SUBDIR/consensus_virus.fna"

    iphop predict \
        --fa_file "$OUTPUT_SUBDIR/consensus_virus.fna" \
        --db_dir "$IPHOP_DB" \
        --out_dir "$OUTPUT_SUBDIR"

    rm -f "$OUTPUT_SUBDIR/consensus_virus.fna"

done

echo "iPHoP completato."
