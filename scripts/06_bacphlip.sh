#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/../config.sh"

eval "$(conda shell.bash hook)"
conda activate "$BACPHLIP_ENV"

mkdir -p "$BACPHLIP_DIR"

find "$GENOMAD_DIR" -type f -name "consensus_virus.fna" | while read -r FILE
do
    SAMPLE=$(basename "$(dirname "$(dirname "$FILE")")")

    OUTPUT_SUBDIR="$BACPHLIP_DIR/$SAMPLE"

    if [ -f "$OUTPUT_SUBDIR/consensus_virus.fna.bacphlip" ]; then
        echo "BacPHLIP già completato per $SAMPLE, salto."
        continue
    fi

    mkdir -p "$OUTPUT_SUBDIR"

    echo "Analizzo $SAMPLE..."

    cp "$FILE" "$OUTPUT_SUBDIR/consensus_virus.fna"

    (
        cd "$OUTPUT_SUBDIR"

        bacphlip \
            -i consensus_virus.fna \
            --multi_fasta \
            -f
    )

    rm -f "$OUTPUT_SUBDIR/consensus_virus.fna"

done

echo "BacPHLIP completato."
