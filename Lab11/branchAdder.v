`timescale 1ns / 1ps

// =============================================================================
// Module: branchAdder
// Description: Computes the branch/jump target address by shifting the
//              halfword-aligned immediate left by 1 bit and adding it to PC.
// =============================================================================
module branchAdder (
    input  wire [31:0] PC,
    input  wire [31:0] imm,
    output wire [31:0] branch_target
);

    wire [31:0] byte_offset = {imm[30:0], 1'b0};
    assign branch_target = PC + byte_offset;

endmodule
