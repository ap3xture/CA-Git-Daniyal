`timescale 1ns / 1ps

// =============================================================================
// Module: AddressDecoder
// Description: Decodes upper address bits [9:8] to select between Data Memory
//              (0x000-0x1FF), LED output (0x200-0x2FF), and switch/button
//              inputs (0x300-0x3FF).
// =============================================================================
module AddressDecoder (
    input  wire [9:0] address,
    input  wire       readEnable,
    input  wire       writeEnable,
    output reg        DataMemWrite,
    output reg        DataMemRead,
    output reg        LEDWrite,
    output reg        SwitchReadEnable
);

    wire [1:0] region_sel = address[9:8];

    always @(*) begin
        DataMemWrite     = 1'b0;
        DataMemRead      = 1'b0;
        LEDWrite         = 1'b0;
        SwitchReadEnable = 1'b0;

        case (region_sel)
            2'b00,
            2'b01: begin
                DataMemWrite = writeEnable;
                DataMemRead  = readEnable;
            end
            2'b10: begin
                LEDWrite = writeEnable;
            end
            2'b11: begin
                SwitchReadEnable = readEnable;
            end
            default: begin
                // Keep all enables deasserted
            end
        endcase
    end

endmodule
