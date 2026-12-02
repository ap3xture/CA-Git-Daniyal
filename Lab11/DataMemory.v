`timescale 1ns / 1ps

// =============================================================================
// Module: DataMemory
// Description: 128-word (512-byte) word-aligned RAM with synchronous writes
//              and combinational reads.
// =============================================================================
module DataMemory (
    input  wire        clk,
    input  wire [31:0] address,
    input  wire [31:0] writedata,
    input  wire        memwrite,
    output wire [31:0] readdata
);

    reg [31:0] mem [0:127];
    integer idx;

    wire [6:0] word_addr = address[8:2];

    initial begin
        for (idx = 0; idx < 128; idx = idx + 1) begin
            mem[idx] = 32'h0000_0000;
        end
    end

    always @(posedge clk) begin
        if (memwrite) begin
            mem[word_addr] <= writedata;
        end
    end

    assign readdata = mem[word_addr];

endmodule
