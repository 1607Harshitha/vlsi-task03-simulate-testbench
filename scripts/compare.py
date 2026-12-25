#!/usr/bin/env python3
"""Independent check: compare the testbench's CSV against the ORIGINAL practice-data.csv (not cases.txt)."""
import csv, sys
orig = list(csv.DictReader(open("input/practice-data.csv", newline="")))
obs  = {r["case_id"]: r for r in csv.DictReader(open("output/observed_vs_expected.csv", newline=""))}
bad = []
for o in orig:
    s = obs.get(o["case_id"])
    if s is None: bad.append((o["case_id"], "missing from simulation output")); continue
    if any(s[k] != o[k] for k in ("reset","enable","input_a","input_b")): bad.append((o["case_id"], "inputs differ"))
    if s["expected_output"] != o["expected_output"]: bad.append((o["case_id"], "expected differs from original CSV"))
    if s["observed_output"] != o["expected_output"]: bad.append((o["case_id"], f"observed {s['observed_output']} != expected {o['expected_output']}"))
combos = {(o["reset"],o["enable"],o["input_a"],o["input_b"]) for o in orig}
print(f"compared {len(orig)} rows against original CSV: {len(orig)-len({b[0] for b in bad})} match, {len({b[0] for b in bad})} differ")
print(f"input combinations exercised: {len(combos)}/16")
for b in bad: print("  DIFF", *b)
sys.exit(1 if bad else 0)
