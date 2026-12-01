#!/usr/bin/env python3

import pandas as pd
import os
import sys
from pathlib import Path

BASE_DIR = Path(sys.argv[1])

def find_file(base_dir, pattern):
    for root, dirs, files in os.walk(base_dir):
        for f in files:
            if pattern in f:
                return os.path.join(root, f)
    return None

def load_tsv(path):
    return pd.read_csv(path, sep="\t", dtype=str)

def convert_strand(s):
    if s in ["1", 1]:
        return "+"
    if s in ["-1", -1]:
        return "-"
    return s

for sample_dir in BASE_DIR.iterdir():

    if not sample_dir.is_dir():
        continue

    sample = sample_dir.name

    print(f"\n=== {sample} ===")

    pharokka_dir = sample_dir / "pharokka"
    phold_dir = sample_dir / "phold"
    phynteny_dir = sample_dir / "phynteny"

    pharokka_file = find_file(
        pharokka_dir,
        "_cds_final_merged_output.tsv"
    )

    phold_file = find_file(
        phold_dir,
        "_per_cds_predictions.tsv"
    )

    phynteny_file = find_file(
        phynteny_dir,
        "phynteny_table.tsv"
    )

    if pharokka_file is None:
        print(f"Skip {sample}: Pharokka output missing")
        continue

    pharokka = load_tsv(pharokka_file)
    pharokka.columns = pharokka.columns.str.lower()

    cols_pharokka = [
        "gene", "start", "stop", "strand",
        "mmseqs_seqidentity", "mmseqs_eval", "annot"
    ]

    df = pharokka[cols_pharokka].copy()

    df["start"] = df["start"].astype(int)
    df["stop"] = df["stop"].astype(int)

    df["start_norm"] = df[["start", "stop"]].min(axis=1)
    df["end_norm"] = df[["start", "stop"]].max(axis=1)

    if phold_file:

        phold = load_tsv(phold_file)
        phold.columns = phold.columns.str.lower()

        if "product" in phold.columns:
            phold = phold.rename(
                columns={"product": "product_phold"}
            )

        cols = [
            "cds_id",
            "product_phold",
            "annotation_method",
            "annotation_confidence"
        ]

        phold = phold[[c for c in cols if c in phold.columns]]

        df = df.merge(
            phold,
            how="left",
            left_on="gene",
            right_on="cds_id"
        )

        df = df.drop(columns=["cds_id"], errors="ignore")

    df["product_phynteny"] = None

    if phynteny_file:

        phynteny = load_tsv(phynteny_file)
        phynteny.columns = phynteny.columns.str.lower()

        phynteny["start"] = phynteny["start"].astype(int)
        phynteny["end"] = phynteny["end"].astype(int)

        phynteny["strand"] = phynteny["strand"].apply(convert_strand)

        phynteny["start_norm"] = phynteny[["start", "end"]].min(axis=1)
        phynteny["end_norm"] = phynteny[["start", "end"]].max(axis=1)

        if "product" in phynteny.columns:
            phynteny = phynteny.rename(
                columns={"product": "product_phynteny"}
            )

        TOL = 3

        for idx, row in df.iterrows():

            subset = phynteny[
                phynteny["strand"] == row["strand"]
            ]

            for _, p in subset.iterrows():

                if (
                    abs(row["start_norm"] - p["start_norm"]) <= TOL
                    and
                    abs(row["end_norm"] - p["end_norm"]) <= TOL
                ):
                    df.at[idx, "product_phynteny"] = \
                        p.get("product_phynteny")
                    break

    df.fillna("NA", inplace=True)

    out_file = sample_dir / f"{sample}_merged.tsv"

    df.to_csv(
        out_file,
        sep="\t",
        index=False
    )

    print(f"Saved {out_file}")
