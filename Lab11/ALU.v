`timescale 1ns / 1ps

// =============================================================================
// Module: ALU
// Description: 32-bit Arithmetic Logic Unit supporting AND, OR, ADD, XOR,
//              logical shifts (SLL, SRL), SUB, and Zero flag output.
// =============================================================================
module ALU (
    input  wire [31:0] A,
    input  wire [31:0] B,
    input  wire [3:0]  ALUControl,
    output reg  [31:0] ALUResult,
    output wire        Zero
);

    localparam [3:0] ALU_AND = 4'b0000;
    localparam [3:0] ALU_OR  = 4'b0001;
    localparam [3:0] ALU_ADD = 4'b0010;
    localparam [3:0] ALU_XOR = 4'b0011;
    localparam [3:0] ALU_SLL = 4'b0100;
    localparam [3:0] ALU_SRL = 4'b0101;
    localparam [3:0] ALU_SUB = 4'b0110;

    always @(*) begin
        case (ALUControl)
            ALU_AND: ALUResult = A & B;
            ALU_OR:  ALUResult = A | B;
            ALU_ADD: ALUResult = A + B;
            ALU_XOR: ALUResult = A ^ B;
            ALU_SLL: ALUResult = A << B[4:0];
            ALU_SRL: ALUResult = A >> B[4:0];
            ALU_SUB: ALUResult = A - B;
            default: ALUResult = 32'h0000_0000;
        endcase
    end

    assign Zero = (ALUResult == 32'h0000_0000);

endmodule
