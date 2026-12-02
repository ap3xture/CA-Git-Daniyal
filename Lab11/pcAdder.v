`timescale 1ns / 1ps

// =============================================================================
// Module: pcAdder
// Description: Combinational adder that computes the next sequential
//              instruction address (PC + 4).
// =============================================================================
module pcAdder (
    input  wire [31:0] PC,
    output wire [31:0] PC_plus4
);

    assign PC_plus4 = PC + 32'd4;

endmodule
