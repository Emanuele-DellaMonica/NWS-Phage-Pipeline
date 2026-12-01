#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/../config.sh"
mkdir -p "$PROJECT_DIR/results"

echo "========================================"
echo "NWS Phage Pipeline"
echo "========================================"

echo "[1/8] NanoStat"
bash scripts/01.basecalling_stats.sh

echo "[2/8] Flye"
bash scripts/02_flye_assembly.sh

echo "[3/8] Medaka"
bash scripts/03_medaka_polishing.sh

echo "[4/8] MetaQUAST"
bash scripts/04_metaquast.sh

echo "[5/8] geNomad"
bash scripts/05_genomad.sh

echo "[6/8] BACPHLIP"
bash scripts/06_bacphlip.sh

echo "[7/8]"
bash scripts/07_iphop.sh

echo "[8/8]"
bash scripts/08_annotation.sh

echo "========================================"
echo "Done!"
echo "========================================"

