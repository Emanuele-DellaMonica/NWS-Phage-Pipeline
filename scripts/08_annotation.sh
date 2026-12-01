#!/bin/bash

set -eo pipefail

source "$(dirname "$0")/../config.sh"

mkdir -p "$ANNOTATION_DIR"

find "$GENOMAD_DIR" -type f -name "consensus_virus.fna" | while read -r FILE
do

    SAMPLE=$(basename "$(dirname "$(dirname "$FILE")")")

    SAMPLE_DIR="$ANNOTATION_DIR/$SAMPLE"

    PHAROKKA_OUT="$SAMPLE_DIR/pharokka"
    PHOLD_OUT="$SAMPLE_DIR/phold"
    CORRECTED_OUT="$SAMPLE_DIR/phold_corrected"
    PHYNTENY_OUT="$SAMPLE_DIR/phynteny"

    CONSENSUS_FILE="$SAMPLE_DIR/${SAMPLE}_annotation_consensus.tsv"

    if [ -f "$CONSENSUS_FILE" ]; then
        echo "Annotazione già completata per $SAMPLE, salto."
        continue
    fi

    echo "========================================"
    echo "Processing $SAMPLE"
    echo "========================================"

    mkdir -p "$SAMPLE_DIR"

    ###################################
    # PHAROKKA
    ###################################

    eval "$(conda shell.bash hook)"
    conda activate "$PHAROKKA_ENV"

    if [ ! -d "$PHAROKKA_OUT" ]; then

        pharokka.py \
            -i "$FILE" \
            -o "$PHAROKKA_OUT" \
            -d "$PHAROKKA_DB" \
            -p "$SAMPLE" \
            -t "$THREADS" \
            -m \
            -f

    fi

    ###################################
    # FILE CANONICI
    ###################################

    if [ -f "$PHAROKKA_OUT/prodigal-gv.ffn" ]; then
        cp "$PHAROKKA_OUT/prodigal-gv.ffn" \
           "$SAMPLE_DIR/${SAMPLE}.fna"
    fi

    ###################################
    # PHOLD
    ###################################

    eval "$(conda shell.bash hook)"
    export MKL_INTERFACE_LAYER=""

    conda activate "$PHOLD_ENV"

    if [ ! -d "$PHOLD_OUT" ]; then

        GBK=$(find "$PHAROKKA_OUT" -name "*.gbk" | head -n 1)

        phold run \
            -i "$GBK" \
            -o "$PHOLD_OUT" \
            -p "$SAMPLE" \
            --cpu \
            -f \
            -t "$THREADS"

    fi

    ###################################
    # FIX STRAND PHOLD
    ###################################

    if [ ! -d "$CORRECTED_OUT" ]; then

        mkdir -p "$CORRECTED_OUT"

        export PHOLD_OUT
        export CORRECTED_OUT

        python scripts/fix_phold_gbk.py

    fi

    ###################################
    # FILE GBK FINALE
    ###################################

    CORRECTED_GBK=$(find "$CORRECTED_OUT" -name "*.gbk" | head -n 1)

    if [ -n "${CORRECTED_GBK:-}" ]; then
        cp "$CORRECTED_GBK" \
           "$SAMPLE_DIR/${SAMPLE}.gbk"
    fi

    ###################################
    # PHYNTENY
    ###################################

    eval "$(conda shell.bash hook)"
    conda activate "$PHYNTENY_ENV"

    if [ ! -d "$PHYNTENY_OUT" ]; then

        mkdir -p "$PHYNTENY_OUT"

        find "$CORRECTED_OUT" -type f -name "*.gbk" | while read -r GBK
        do

            TMP_OUT="$PHYNTENY_OUT/tmp"

            phynteny \
                "$GBK" \
                -o "$TMP_OUT" \
                -f || true

            find "$TMP_OUT" -maxdepth 1 -type f \
                -exec mv {} "$PHYNTENY_OUT/" \;

            rm -rf "$TMP_OUT"

        done

    fi

    ###################################
    # FIX PHYNTENY + TABLE
    ###################################

    python scripts/phynteny_postprocess.py "$PHYNTENY_OUT"

done

###################################
# MERGE
###################################

python scripts/merge_annotations.py "$ANNOTATION_DIR"

###################################
# CONSENSUS
###################################

python scripts/annotation_consensus.py "$ANNOTATION_DIR"

echo "========================================"
echo "Annotation completed."
echo "========================================"
