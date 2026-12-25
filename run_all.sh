#!/usr/bin/env bash
# Reproduce everything from the project root. Needs python3, iverilog, yosys.
set -u
mkdir -p logs output spec synth
python3 scripts/gen.py | tee logs/gen.log; echo "gen.py exit: ${PIPESTATUS[0]}" | tee -a logs/gen.log
# 1) lint + RTL simulation (main testbench run)
iverilog -g2012 -Wall -o logs/rtl.vvp rtl/ctrl_and.v tb/tb_ctrl.v 2> logs/lint.log; echo "iverilog -Wall warnings: $(grep -c '^warning' logs/lint.log)" | tee -a logs/lint.log
vvp logs/rtl.vvp > logs/sim_rtl.log; grep TB_SUMMARY logs/sim_rtl.log
python3 scripts/compare.py | tee logs/compare.log
# 2) comparator self-test: feed a deliberately wrong expected value, the TB must report exactly that FAIL
vvp logs/rtl.vvp +cases=spec/cases_corrupt.txt +out=logs/selftest.csv > logs/selftest.log; grep -E "TB_SUMMARY|FAIL" logs/selftest.log
# 3) mutation test (testbench must catch broken designs)
scripts/mutation_test.sh
# 4) synthesis + gate-level simulation with the SAME testbench
yosys -q -l logs/yosys.log -p "read_verilog -sv rtl/ctrl_and.v; hierarchy -check -top ctrl_and; proc; check -assert; synth -top ctrl_and; write_verilog -noattr synth/ctrl_and_netlist.v"
iverilog -g2012 -o logs/gl.vvp synth/ctrl_and_netlist.v tb/tb_ctrl.v && vvp logs/gl.vvp +out=logs/gate_level.csv > logs/sim_gate.log; grep TB_SUMMARY logs/sim_gate.log
python3 scripts/make_validation.py
