#!/usr/bin/env python3
"""Build output/validation.csv ONLY from observed logs/CSVs (nothing typed by hand)."""
import csv, re
rd = lambda p: open(p).read()
gen, lint, cmp_, st, mut, rtl, gate = map(rd, ["logs/gen.log","logs/lint.log","logs/compare.log","logs/selftest.log","logs/mutation.log","logs/sim_rtl.log","logs/sim_gate.log"])
obs = {r["case_id"]: r for r in csv.DictReader(open("output/observed_vs_expected.csv"))}
summ = lambda t: tuple(map(int, re.search(r"total=(\d+) pass=(\d+) fail=(\d+)", t).groups()))
rt, rp, rf = summ(rtl); gt, gp, gf = summ(gate); stt, stp, stf = summ(st)
mf = {a:int(b) for a,b in re.findall(r"MUTANT (\S+) fails=(\d+)", mut)}
warn = int(re.search(r"warnings: (\d+)", lint).group(1))
match = re.search(r"(\d+) match, (\d+) differ", cmp_); combos = re.search(r"exercised: (\d+)/16", cmp_).group(1)
P = lambda c: "PASS" if c else "FAIL"
g = lambda k: obs[k]["observed_output"]
rows = [
 ["T01","Normal case T08 (reset=0,enable=1,a=1,b=1)","observed 1 (expected 1)",f"observed {g('T08')}",P(obs['T08']['result']=='PASS' and g('T08')=='1'),"output/observed_vs_expected.csv row T08; logs/sim_rtl.log"],
 ["T02","All 16 practice rows: testbench result AND independent compare vs original CSV","16/16 match, TB fail=0",f"{match.group(1)}/16 match, TB total={rt} pass={rp} fail={rf}",P(match.group(1)=='16' and match.group(2)=='0' and rf==0),"logs/compare.log; logs/sim_rtl.log"],
 ["T03","Missing input: empty input_b (synthetic S01) in loader","Row rejected, not defaulted","Rejected" if "S01_SYNTHETIC_MISSING" in gen else "accepted",P("S01_SYNTHETIC_MISSING" in gen),"logs/gen.log; input/synthetic-negative.csv"],
 ["T03b","Missing input in testbench: input_b=X with enable=1","observed x (not a guessed 0/1)",f"observed {g('SYN_MISSING_B_ENABLE1')}",P(g('SYN_MISSING_B_ENABLE1')=='x' and obs['SYN_MISSING_B_ENABLE1']['result']=='PASS'),"output/observed_vs_expected.csv row SYN_MISSING_B_ENABLE1"],
 ["T04","Constraint violation: input_a=2 (synthetic S02)","Row rejected","Rejected" if "S02_SYNTHETIC_NONBINARY" in gen else "accepted",P("S02_SYNTHETIC_NONBINARY" in gen),"logs/gen.log"],
 ["T04b","Constraint violation: reset asserted mid-cycle (synchronous-reset constraint)","y holds 1 until edge, then 0",f"before edge {g('SYN_RESET_MIDCYCLE_HOLDS')}, after edge {g('SYN_RESET_TAKES_EFFECT_AT_EDGE')}",P(g('SYN_RESET_MIDCYCLE_HOLDS')=='1' and g('SYN_RESET_TAKES_EFFECT_AT_EDGE')=='0'),"output/observed_vs_expected.csv; logs/wave.vcd"],
 ["T05","Comparator self-test: one expected value deliberately wrong (T08 expected flipped to 0)","Exactly 1 FAIL, on T08",f"fail={stf}, T08 line: "+("FAIL" if re.search(r"T08 .*FAIL", st) else "no FAIL"),P(stf==1 and re.search(r"T08 .*FAIL", st) is not None),"logs/selftest.log"],
 ["T06","Mutation test: broken designs (AND->OR, async reset, weak reset)","Testbench FAILs for every mutant",", ".join(f"{k}:{v} fails" for k,v in mf.items()),P(len(mf)==3 and all(v>0 for v in mf.values())),"logs/mutation.log; logs/mut/"],
 ["T07","Same testbench on Yosys gate-level netlist","Same result as RTL (all pass)",f"total={gt} pass={gp} fail={gf}",P(gt==rt and gf==0),"logs/sim_gate.log; synth/ctrl_and_netlist.v"],
 ["T08","Input coverage of practice data","16 of 16 combinations",f"{combos} of 16",P(combos=='16'),"logs/compare.log"],
 ["T09","Lint: iverilog -Wall (RTL + testbench)","0 warnings",f"{warn} warnings",P(warn==0),"logs/lint.log"],
]
with open("output/validation.csv","w",newline="") as f:
    w=csv.writer(f,lineterminator="\n"); w.writerow(["test_id","test_case","expected","observed","pass_fail","evidence"]); w.writerows(rows)
for r in rows: print(r[0], r[4], "|", r[3])
