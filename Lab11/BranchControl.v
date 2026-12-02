`timescale 1ns / 1ps

// =============================================================================
// Module: BranchControl
// Description: Resolves PC selection for unconditional jumps (JAL) and
//              conditional branches (BEQ, BNE) using the ALU Zero flag.
// =============================================================================
module BranchControl (
    input  wire       Branch,
    input  wire       Jump,
    input  wire [2:0] funct3,
    input  wire       Zero,
    output reg        PCSrc
);

    localparam [2:0] FUNCT3_BEQ = 3'b000;
    localparam [2:0] FUNCT3_BNE = 3'b001;

    always @(*) begin
        if (Jump) begin
            PCSrc = 1'b1;
        end else if (Branch) begin
            case (funct3)
                FUNCT3_BEQ: PCSrc = Zero;
                FUNCT3_BNE: PCSrc = ~Zero;
                default:    PCSrc = 1'b0;
            endcase
        end else begin
            PCSrc = 1'b0;
        end
    end

endmodule
