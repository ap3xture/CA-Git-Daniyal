`timescale 1ns / 1ps

// =============================================================================
// Module: MainControl
// Description: Main opcode decoder generating datapath and memory control
//              signals for the single-cycle RV32I processor.
// =============================================================================
module MainControl (
    input  wire [6:0] opcode,
    output reg        RegWrite,
    output reg  [1:0] ALUOp,
    output reg        MemRead,
    output reg        MemWrite,
    output reg        ALUSrc,
    output reg        MemtoReg,
    output reg        Branch,
    output reg        Jump,
    output reg        Jalr
);

    localparam [6:0] OP_RTYPE   = 7'b0110011;
    localparam [6:0] OP_ITYPE   = 7'b0010011;
    localparam [6:0] OP_LOAD    = 7'b0000011;
    localparam [6:0] OP_STORE   = 7'b0100011;
    localparam [6:0] OP_BRANCH  = 7'b1100011;
    localparam [6:0] OP_JAL     = 7'b1101111;
    localparam [6:0] OP_JALR    = 7'b1100111;

    always @(*) begin
        // Default inactive state to avoid inferred latches
        RegWrite = 1'b0;
        ALUOp    = 2'b00;
        MemRead  = 1'b0;
        MemWrite = 1'b0;
        ALUSrc   = 1'b0;
        MemtoReg = 1'b0;
        Branch   = 1'b0;
        Jump     = 1'b0;
        Jalr     = 1'b0;

        case (opcode)
            OP_RTYPE: begin
                RegWrite = 1'b1;
                ALUOp    = 2'b10;
            end

            OP_ITYPE: begin
                RegWrite = 1'b1;
                ALUSrc   = 1'b1;
                ALUOp    = 2'b00;
            end

            OP_LOAD: begin
                RegWrite = 1'b1;
                MemRead  = 1'b1;
                ALUSrc   = 1'b1;
                MemtoReg = 1'b1;
                ALUOp    = 2'b00;
            end

            OP_STORE: begin
                MemWrite = 1'b1;
                ALUSrc   = 1'b1;
                ALUOp    = 2'b00;
            end

            OP_BRANCH: begin
                Branch   = 1'b1;
                ALUOp    = 2'b01;
            end

            OP_JAL: begin
                RegWrite = 1'b1;
                Jump     = 1'b1;
            end

            OP_JALR: begin
                RegWrite = 1'b1;
                ALUSrc   = 1'b1;
                Jalr     = 1'b1;
                ALUOp    = 2'b00;
            end

            default: begin
                // Retain safe defaults
            end
        endcase
    end

endmodule
