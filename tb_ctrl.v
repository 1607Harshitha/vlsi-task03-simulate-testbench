// -----------------------------------------------------------------------------
// tb_ctrl.v : self-checking testbench for ctrl_and (Task 03). SYNTHETIC practice data.
// Reads  : spec/cases.txt   (case_id reset enable input_a input_b expected) - made from practice-data.csv
// Writes : output/observed_vs_expected.csv (one row per case, PASS/FAIL) + console summary
// Method : inputs change on the FALLING edge, output is sampled 1 ns AFTER the rising edge,
//          compared with === so X/Z mismatches are caught (not hidden like with ==).
// Plusargs (optional): +cases=<file>  +out=<file>
// -----------------------------------------------------------------------------
`timescale 1ns/1ps
module tb_ctrl;
    reg clk = 0, reset = 0, enable = 0, a = 0, b = 0;
    wire y;
    ctrl_and dut (.clk(clk), .reset(reset), .enable(enable), .input_a(a), .input_b(b), .y(y));
    always #5 clk = ~clk;                       // 10 ns period

    integer fin, fout, rc, total, pass_n, fail_n;
    reg [255:0] cid;
    reg r, e, ia, ib, exp;
    reg [1023:0] cases_file, out_file;

    // log one comparison: prints a console line and appends a CSV row
    task log_row(input [255:0] name, input rr, ee, aa, bb, input expv, input obsv);
        reg ok;
        begin
            ok = (expv === obsv);
            total = total + 1;
            if (ok) pass_n = pass_n + 1; else fail_n = fail_n + 1;
            $display("%0s reset=%b enable=%b a=%b b=%b expected=%b observed=%b %0s",
                     name, rr, ee, aa, bb, expv, obsv, ok ? "PASS" : "FAIL");
            $fwrite(fout, "%0s,%b,%b,%b,%b,%b,%b,%0s\n", name, rr, ee, aa, bb, expv, obsv, ok ? "PASS" : "FAIL");
        end
    endtask

    // apply one vector and return after the next rising edge
    task apply(input rr, ee, aa, bb);
        begin
            @(negedge clk); reset = rr; enable = ee; a = aa; b = bb;
            @(posedge clk); #1;
        end
    endtask

    initial begin
        total = 0; pass_n = 0; fail_n = 0;
        if (!$value$plusargs("cases=%s", cases_file)) cases_file = "spec/cases.txt";
        if (!$value$plusargs("out=%s",   out_file))   out_file   = "output/observed_vs_expected.csv";
        fin  = $fopen(cases_file, "r");
        fout = $fopen(out_file,  "w");
        if (fin == 0 || fout == 0) begin $display("TB_ERROR cannot open files"); $finish; end
        $fwrite(fout, "case_id,reset,enable,input_a,input_b,expected_output,observed_output,result\n");
        $dumpfile("logs/wave.vcd"); $dumpvars(0, tb_ctrl);

        // --- A. power-up: nothing has clocked yet, so y must still be unknown
        #1 log_row("SYN_POWERUP_BEFORE_FIRST_EDGE", reset, enable, a, b, 1'bx, y);

        // --- B. every row of practice-data.csv
        rc = $fscanf(fin, "%s %b %b %b %b %b\n", cid, r, e, ia, ib, exp);
        while (rc == 6) begin
            apply(r, e, ia, ib);
            log_row(cid, r, e, ia, ib, exp, y);
            rc = $fscanf(fin, "%s %b %b %b %b %b\n", cid, r, e, ia, ib, exp);
        end

        // --- C. directed SYNTHETIC cases (not in practice-data.csv)
        apply(0,1,1,1'bx);                      // missing input_b, enable=1  -> must be X, not a guessed 0/1
        log_row("SYN_MISSING_B_ENABLE1", 0,1,1,1'bx, 1'bx, y);
        apply(0,0,1,1'bx);                      // missing input_b, enable=0  -> masked to 0
        log_row("SYN_MISSING_B_ENABLE0_MASKED", 0,0,1,1'bx, 1'b0, y);
        apply(0,1,1,1);                         // run: y=1
        log_row("SYN_RUN_Y1", 0,1,1,1, 1'b1, y);
        #2 reset = 1;                           // reset asserted mid-cycle, no clock edge yet
        #1 log_row("SYN_RESET_MIDCYCLE_HOLDS", 1,1,1,1, 1'b1, y);
        @(posedge clk); #1;
        log_row("SYN_RESET_TAKES_EFFECT_AT_EDGE", 1,1,1,1, 1'b0, y);
        apply(0,1,1,1);                         // reset released, inputs still 1
        log_row("SYN_RESET_RELEASE_Y1", 0,1,1,1, 1'b1, y);

        $display("TB_SUMMARY total=%0d pass=%0d fail=%0d", total, pass_n, fail_n);
        $fclose(fin); $fclose(fout);
        $finish;
    end
endmodule
