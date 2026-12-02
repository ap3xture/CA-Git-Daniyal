`timescale 1ns / 1ps

// =============================================================================
// Module: RegisterFile
// Description: 32x32-bit dual-read, single-write register file for RV32I.
//              Register x0 is hardwired to zero.
// =============================================================================
module RegisterFile (
    input  wire        clk,
    input  wire        rst,
    input  wire        WriteEnable,
    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    input  wire [4:0]  rd,
    input  wire [31:0] WriteData,
    output wire [31:0] ReadData1,
    output wire [31:0] ReadData2
);

    reg [31:0] regs [0:31];
    integer idx;

    // Asynchronous reads with x0 hardwired to zero
    assign ReadData1 = (rs1 == 5'd0) ? 32'h0000_0000 : regs[rs1];
    assign ReadData2 = (rs2 == 5'd0) ? 32'h0000_0000 : regs[rs2];

    // Synchronous write with asynchronous active-high reset
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (idx = 0; idx < 32; idx = idx + 1) begin
                regs[idx] <= 32'h0000_0000;
            end
        end else if (WriteEnable && (rd != 5'd0)) begin
            regs[rd] <= WriteData;
        end
    end

endmodule
