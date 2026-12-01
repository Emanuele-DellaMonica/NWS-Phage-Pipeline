#!/usr/bin/env python3

import pandas as pd
import sys
from pathlib import Path

BASE_DIR = Path(sys.argv[1])

BAD_VALUES = {
    "hypothetical protein",
    "hypotethical protein",
    "none",
    "na",
    "n/a",
    "",
    "NA"
}

def is_bad(value):
    return str(value).strip().lower() in BAD_VALUES

def choose_annotation(row):

    annot = row.get("annot", "")
    phold = row.get("product_phold", "")
    phynt = row.get("product_phynteny", "")

    if not is_bad(annot):
        return annot

    if not is_bad(phold):
        return phold

    if not is_bad(phynt):
        return phynt

    return "hypothetical protein"

for merged_file in BASE_DIR.rglob("*_merged.tsv"):

    sample = merged_file.stem.replace("_merged", "")

    df = pd.read_csv(
        merged_file,
        sep="\t"
    )

    df["annotation_consensus"] = \
        df.apply(choose_annotation, axis=1)

    out_df = df[
        ["gene", "start", "stop", "annotation_consensus"]
    ]

    out_file = merged_file.parent / \
        f"{sample}_annotation_consensus.tsv"

    out_df.to_csv(
        out_file,
        sep="\t",
        index=False
    )

    print(f"Saved {out_file}")
