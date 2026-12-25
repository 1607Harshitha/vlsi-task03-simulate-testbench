#!/usr/bin/env python3
"""Strictly load practice-data.csv; write spec/cases.txt (testbench input, case_id kept as text).
Missing / non-binary values are rejected and reported, never replaced. Also builds a corrupted copy for the
comparator self-test (one expected_output flipped on purpose)."""
import csv, sys
FIELDS = ["case_id","reset","enable","input_a","input_b","expected_output"]
def load(path):
    ok, rej = [], []
    with open(path, newline="") as f:
        rd = csv.DictReader(f); assert rd.fieldnames == FIELDS, rd.fieldnames
        for n,row in enumerate(rd, start=2):
            bad = [k for k in FIELDS[1:] if row[k] not in ("0","1")]
            (rej if bad else ok).append((n,row["case_id"],bad,row) if bad else [row[k] for k in FIELDS])
    return ok, rej
rows, rej = load("input/practice-data.csv")
print(f"practice-data.csv: {len(rows)} valid rows, {len(rej)} rejected")
open("spec/cases.txt","w").write("".join(" ".join(r)+"\n" for r in rows))
bad = [r[:] for r in rows]; bad[7][5] = "0"          # T08 expected 1 -> 0 (deliberate error)
open("spec/cases_corrupt.txt","w").write("".join(" ".join(r)+"\n" for r in bad))
print("wrote spec/cases.txt and spec/cases_corrupt.txt (T08 expected deliberately flipped)")
# synthetic negative file has an empty expected_output column by design -> only inputs are checked
with open("input/synthetic-negative.csv", newline="") as f:
    nrej = 0
    for n,row in enumerate(csv.DictReader(f), start=2):
        badf = [k for k in FIELDS[1:5] if row[k] not in ("0","1")]
        if badf: nrej += 1; print(f"  REJECTED line {n} {row['case_id']}: invalid fields {badf}")
print(f"synthetic-negative.csv: {nrej} rejected")
sys.exit(0 if not rej and nrej == 2 else 1)
