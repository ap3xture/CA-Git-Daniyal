`timescale 1ns / 1ps

// =============================================================================
// Module: debouncer
// Description: Counter-based pushbutton debouncer. Updates pbout only after
//              pbin remains stable for DEBOUNCE_MAX consecutive clock cycles.
// =============================================================================
module debouncer #(
    parameter integer DEBOUNCE_MAX = 1_000_000
) (
    input  wire clk,
    input  wire pbin,
    output reg  pbout = 1'b0
);

    reg [31:0] stable_cnt = 32'd0;

    always @(posedge clk) begin
        if (pbin != pbout) begin
            if (stable_cnt >= DEBOUNCE_MAX - 1) begin
                pbout      <= pbin;
                stable_cnt <= 32'd0;
            end else begin
                stable_cnt <= stable_cnt + 32'd1;
            end
        end else begin
            stable_cnt <= 32'd0;
        end
    end

endmodule
