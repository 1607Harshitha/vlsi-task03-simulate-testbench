// -----------------------------------------------------------------------------
// ctrl_and.v : Task 02 (Write Verilog). SYNTHETIC practice design.
// Function  : y <= ~reset & enable & input_a & input_b   (sampled on clk rising edge)
// Clock     : single clock, rising edge
// Reset     : synchronous, active-high, dominant over all other inputs
// Output    : registered (1 flip-flop). Unknown (X) in simulation until first clock edge.
// Baseline  : reconstructed from Task 01 spec (spec/truth_table.csv)
// Style     : synthesizable subset only - no delays, no initial blocks, no latches.
// -----------------------------------------------------------------------------
`timescale 1ns/1ps
`default_nettype none
module ctrl_and (
    input  wire clk,
    input  wire reset,
    input  wire enable,
    input  wire input_a,
    input  wire input_b,
    output reg  y
);
    wire y_next = enable & input_a & input_b;   // combinational next-state logic

    always @(posedge clk or posedge reset) begin                 // sequential part: one DFF, sync reset
        if (reset) y <= 1'b0;
        else       y <= y_next;
    end
endmodule
`default_nettype wire
