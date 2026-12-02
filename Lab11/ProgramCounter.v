`timescale 1ns / 1ps

// =============================================================================
// Module: ProgramCounter
// Description: 32-bit Program Counter register with asynchronous active-high
//              reset for a single-cycle RV32I processor.
// =============================================================================
module ProgramCounter (
    input  wire        clk,
    input  wire        rst,
    input  wire [31:0] PC_in,
    output reg  [31:0] PC_out
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            PC_out <= 32'h0000_0000;
        end else begin
            PC_out <= PC_in;
        end
    end

endmodule
