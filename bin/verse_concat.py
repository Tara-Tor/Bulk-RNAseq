#!/usr/bin/env python3

"""
verse_concat.py
---------------
Combine VERSE output .exon.txt files into one counts matrix (CSV).

Usage:
    ./verse_concat.py -i sample1.exon.txt sample2.exon.txt ... -o verse_concat.csv
"""

import argparse
import pandas as pd
import os

def main():
    parser = argparse.ArgumentParser(description="Merge VERSE exon count files into a single counts matrix.")
    parser.add_argument(
        "-i", "--inputs", nargs="+", required=True,
        help="List of VERSE .exon.txt files to merge."
    )
    parser.add_argument(
        "-o", "--output", required=True,
        help="Path to output merged CSV file."
    )
    args = parser.parse_args()

    dfs = []
    for f in args.inputs:
        sample_name = os.path.basename(f).split(".")[0]  # e.g. sample1 from sample1.exon.txt
        df = pd.read_csv(f, sep="\t", header=None)
        
        # Detect if VERSE includes a header
        # Typically, columns are: GeneID, count
        # Adjust this if your files have extra annotation columns
        if len(df.columns) < 2:
            raise ValueError(f"File {f} doesn't look like a valid VERSE output.")
        
        df = df.iloc[:, [0, 1]]
        df.columns = ["GeneID", sample_name]
        dfs.append(df)

    # Merge all on GeneID
    merged = dfs[0]
    for df in dfs[1:]:
        merged = pd.merge(merged, df, on="GeneID", how="outer")

    merged = merged.fillna(0)
    merged.to_csv(args.output, index=False)

if __name__ == "__main__":
    main()
