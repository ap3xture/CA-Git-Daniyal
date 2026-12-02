`timescale 1ns / 1ps

// =============================================================================
// Module: instructionMemory
// Description: 256-byte byte-addressable instruction ROM initialized from
//              "fsm.mem" and read in little-endian 32-bit word format.
// =============================================================================
module instructionMemory #(
    parameter OPERAND_LENGTH = 31
) (
    input  wire [OPERAND_LENGTH:0] instAddress,
    output reg  [31:0]             instruction
);

    reg [7:0] memory [0:255];
    integer idx;

    initial begin
        for (idx = 0; idx < 256; idx = idx + 1) begin
            memory[idx] = 8'h00;
        end
        $readmemh("fsm.mem", memory, 0, 147);
    end

    always @(*) begin
        instruction = {
            memory[instAddress + 3],
            memory[instAddress + 2],
            memory[instAddress + 1],
            memory[instAddress]
        };
    end

endmodule
