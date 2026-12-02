`timescale 1ns / 1ps

// =============================================================================
// Module: immGen
// Description: Sign-extending immediate generator supporting RV32I I-type,
//              S-type, B-type, and J-type instructions.
//              Note: B-type and J-type outputs omit bit [0]; shifting left by
//                    1 is performed in branchAdder.
// =============================================================================
module immGen (
    input  wire [31:0] instruction,
    output reg  [31:0] imm
);

    localparam [6:0] OP_ALU_IMM = 7'b0010011; // ADDI, etc.
    localparam [6:0] OP_LOAD    = 7'b0000011; // LW
    localparam [6:0] OP_JALR    = 7'b1100111; // JALR
    localparam [6:0] OP_STORE   = 7'b0100011; // SW
    localparam [6:0] OP_BRANCH  = 7'b1100011; // BEQ, BNE
    localparam [6:0] OP_JAL     = 7'b1101111; // JAL

    wire [6:0] opcode = instruction[6:0];
    wire       sign   = instruction[31];

    always @(*) begin
        case (opcode)
            OP_ALU_IMM,
            OP_LOAD,
            OP_JALR: begin
                // I-type immediate: inst[31:20]
                imm = {{20{sign}}, instruction[31:20]};
            end

            OP_STORE: begin
                // S-type immediate: {inst[31:25], inst[11:7]}
                imm = {{20{sign}}, instruction[31:25], instruction[11:7]};
            end

            OP_BRANCH: begin
                // B-type immediate[12:1]: {inst[31], inst[7], inst[30:25], inst[11:8]}
                imm = {{20{sign}}, sign, instruction[7], instruction[30:25], instruction[11:8]};
            end

            OP_JAL: begin
                // J-type immediate[20:1]: {inst[31], inst[19:12], inst[20], inst[30:21]}
                imm = {{12{sign}}, sign, instruction[19:12], instruction[20], instruction[30:21]};
            end

            default: begin
                imm = 32'h0000_0000;
            end
        endcase
    end

endmodule
