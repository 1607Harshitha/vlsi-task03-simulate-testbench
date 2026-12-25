# VLSI Task 03: Simulate Testbench

![Verilog](https://img.shields.io/badge/HDL-Verilog-blue) ![Simulator](https://img.shields.io/badge/sim-Icarus%20Verilog-green) ![Data](https://img.shields.io/badge/data-synthetic-lightgrey)

A self-checking testbench (`tb/tb_ctrl.v`) that simulates the 16 practice cases against the Task 02 module `rtl/ctrl_and.v`, compares observed and expected outputs, and writes the comparison to a CSV. All data is synthetic practice data from the internship.

**Quick start:** `./run_all.sh` (needs python3, iverilog, yosys). Deliverable: `tb/tb_ctrl.v`. Results: `output/observed_vs_expected.csv`, `output/validation.csv`.

## 1. What the testbench does
- Reads `spec/cases.txt` (made from `practice-data.csv` by `scripts/gen.py`; `case_id` kept as text).
- 10 ns clock. Inputs change on the **falling** edge, output is sampled 1 ns after the **rising** edge, so there is no race with the clock.
- Compares with `===`, so an unknown (X) is a mismatch and is not hidden.
- Writes one row per case to `output/observed_vs_expected.csv` (inputs, expected, observed, PASS/FAIL) and prints `TB_SUMMARY total pass fail`.
- Adds 7 clearly labeled synthetic cases (`SYN_*`): power-up X, missing `input_b` with enable=1 (must be X) and enable=0 (masked to 0), reset asserted mid-cycle (holds until the edge), reset release.
- Optional arguments: `+cases=<file>` and `+out=<file>`.

## 2. Workflow (original to output)
`input/practice-data.csv` (unmodified; same file as Tasks 1 and 2) -> `scripts/gen.py` -> `spec/cases.txt` -> `tb/tb_ctrl.v` + `rtl/ctrl_and.v` -> `output/observed_vs_expected.csv` -> `scripts/compare.py` (re-checks it against the **original** CSV, not `cases.txt`) -> `scripts/make_validation.py` -> `output/validation.csv`.

Baseline: `rtl/ctrl_and.v` is the Task 02 module, unchanged (`y <= ~reset & enable & a & b`, synchronous active-high reset).

## 3. Results (all from logs; nothing typed by hand)
| ID | Check | Result |
|---|---|---|
| T01/T02 | Normal case T08; all 16 rows pass in the testbench and in the independent compare | PASS, 16/16 |
| T03/T03b | Missing input: loader rejects empty `input_b`; testbench shows X, not a guess | PASS |
| T04/T04b | Violations: `input_a=2` rejected; reset mid-cycle only acts at next edge | PASS |
| T05 | Comparator self-test: T08 expected flipped on purpose, testbench reports exactly 1 FAIL | PASS |
| T06 | Mutants: AND->OR (8 fails), async reset (1), weak reset (2) are all caught | PASS |
| T07 | Same testbench on the Yosys gate-level netlist: 23/23 | PASS |
| T08/T09 | 16 of 16 input combinations covered; `iverilog -Wall` 0 warnings | PASS |

## 4. Assumptions and limitations
- Inputs must be 0/1. Missing or non-binary values are rejected by the loader, never defaulted. In the testbench a missing value is modeled as X.
- Expected outputs come from `practice-data.csv`. The 7 `SYN_*` cases have expected values that I derived from my Task 01 reset assumptions (synchronous, active-high), so they check the design against my own spec, not an external one.
- The function covers every input combination once. It does not test long sequences or random input, which a simple one-flop design doesn't need.
- Zero-delay simulation only: no timing, setup/hold or metastability. The netlist uses Yosys generic cells, not a vendor library.
- Mutation testing covers three hand-picked faults.
- `input/synthetic-negative.csv` is synthetic and made for the negative tests. The other files in `input/` came from the internship.

## 5. Reproduce
```
./run_all.sh
```
Regenerates `spec/`, `synth/`, `logs/` and `output/`.
