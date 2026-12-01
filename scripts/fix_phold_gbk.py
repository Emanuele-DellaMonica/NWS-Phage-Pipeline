#!/usr/bin/env python3

from Bio import SeqIO
from pathlib import Path
import os

BASE_DIR = Path(os.environ["PHOLD_OUT"])
OUT_BASE = Path(os.environ["CORRECTED_OUT"])

OUT_BASE.mkdir(parents=True, exist_ok=True)

gbk_files = list(BASE_DIR.rglob("*.gbk"))

if not gbk_files:
    print("Nessun file GBK trovato")
    raise SystemExit

for gbk_path in gbk_files:

    parent = gbk_path.parent.relative_to(BASE_DIR)

    out_dir = OUT_BASE / parent
    out_dir.mkdir(parents=True, exist_ok=True)

    fixed_path = out_dir / gbk_path.name

    records = list(
        SeqIO.parse(
            gbk_path,
            "genbank"
        )
    )

    for rec in records:

        for feat in rec.features:

            if feat.type == "CDS":

                strand = feat.location.strand

                if strand is None:
                    strand = 1

                feat.strand = strand

    SeqIO.write(
        records,
        fixed_path,
        "genbank"
    )

print("PHOLD strand correction completed.")
