#!/usr/bin/env python3

from Bio import SeqIO
from pathlib import Path
import pandas as pd
import pickle
import sys

BASE = Path(sys.argv[1])

PHYNTENY_ENV = Path(sys.executable).parent.parent

PHROG_INT = PHYNTENY_ENV / \
"lib/python3.10/site-packages/phynteny_utils/phrog_annotation_info/phrog_integer.pkl"

PHROG_CAT = PHYNTENY_ENV / \
"lib/python3.10/site-packages/phynteny_utils/phrog_annotation_info/integer_category.pkl"

print("Loading PHROG metadata...")

phrog_integer = pickle.load(open(PHROG_INT, "rb"))
phrog_category = pickle.load(open(PHROG_CAT, "rb"))

print("Searching phynteny.gbk files...")

for gbk in BASE.rglob("phynteny.gbk"):

    sample_dir = gbk.parent

    print(f"\nProcessing {gbk}")

    ###################################
    # FIX STRAND
    ###################################

    records = list(
        SeqIO.parse(
            gbk,
            "genbank"
        )
    )

    for rec in records:

        for feat in rec.features:

            if feat.type == "CDS":

                feat.strand = \
                    feat.location.strand or 1

    SeqIO.write(
        records,
        gbk,
        "genbank"
    )

    ###################################
    # TABLE
    ###################################

    rows = []

    for rec in records:

        for feat in rec.features:

            if feat.type != "CDS":
                continue

            start = int(feat.location.start)
            end = int(feat.location.end)

            strand = feat.strand

            phrog = feat.qualifiers.get(
                "phrog",
                ["NA"]
            )[0]

            product = feat.qualifiers.get(
                "product",
                ["NA"]
            )[0]

            if phrog.isdigit():

                category = phrog_category.get(
                    int(phrog),
                    "NA"
                )

            else:

                category = "NA"

            rows.append(
                {
                    "contig": rec.id,
                    "start": start,
                    "end": end,
                    "strand": strand,
                    "phrog": phrog,
                    "category": category,
                    "product": product
                }
            )

    df = pd.DataFrame(rows)

    out_tsv = sample_dir / "phynteny_table.tsv"

    df.to_csv(
        out_tsv,
        sep="\t",
        index=False
    )

    print(f"Generated {out_tsv}")

print("\nDone.")
