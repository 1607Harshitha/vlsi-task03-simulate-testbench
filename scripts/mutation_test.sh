#!/usr/bin/env bash
# Break the RTL on purpose; the testbench MUST report FAIL for each mutant.
mkdir -p logs/mut; : > logs/mutation.log
run() { # name, sed-expression
  sed "$2" rtl/ctrl_and.v > logs/mut/$1.v
  iverilog -g2012 -o logs/mut/$1.vvp logs/mut/$1.v tb/tb_ctrl.v && vvp logs/mut/$1.vvp +out=logs/mut/$1.csv > logs/mut/$1.log
  echo "MUTANT $1 fails=$(grep -c ' FAIL$' logs/mut/$1.log)" | tee -a logs/mutation.log
}
run m1_and_to_or          's/enable & input_a & input_b/enable | input_a | input_b/'
run m2_async_reset        's/always @(posedge clk)/always @(posedge clk or posedge reset)/'
run m3_reset_not_dominant 's/if (reset) y <= 1.b0;/if (reset \&\& !enable) y <= 1'"'"'b0;/'
