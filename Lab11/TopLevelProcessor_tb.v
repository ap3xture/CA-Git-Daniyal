`timescale 1ns / 1ps

// =============================================================================
// Testbench: TopLevelProcessor_tb
// Description: Full-system simulation of TopLevelProcessor running the FSM
//              countdown program (fsm.mem) with switch input and mid-countdown
//              reset verification.
// =============================================================================
module TopLevelProcessor_tb;

    reg         clk         = 1'b0;
    reg         pbin        = 1'b0;
    reg         pbnext      = 1'b0;
    reg  [15:0] physical_sw = 16'd0;
    wire [15:0] physical_leds;

    integer cycle_cnt;
    integer errors = 0;

    // Fast debounce and clock divider parameters for simulation
    TopLevelProcessor #(
        .DEBOUNCE_MAX (2),
        .CLK_DIV      (1)
    ) uut (
        .clk           (clk),
        .pbin          (pbin),
        .pbnext        (pbnext),
        .physical_sw   (physical_sw),
        .physical_leds (physical_leds)
    );

    // 100 MHz clock (10 ns period)
    always #5 clk = ~clk;

    task wait_for_leds;
        input [15:0] expected_val;
        begin
            cycle_cnt = 0;
            while ((physical_leds !== expected_val) && (cycle_cnt < 3000)) begin
                @(posedge clk);
                cycle_cnt = cycle_cnt + 1;
            end
            if (physical_leds !== expected_val) begin
                $display("[FAIL] Timeout waiting for LEDs = %0d (stuck at %0d) at %0t ns",
                         expected_val, physical_leds, $time);
                errors = errors + 1;
            end else begin
                $display("[PASS] LEDs reached %0d at %0t ns", expected_val, $time);
            end
        end
    endtask

    initial begin
        // Shorten software delay loop (2^18 -> 2^2) for rapid simulation
        #1;
        uut.imem.memory[8'h6E] = 8'h20;
        uut.imem.memory[8'h6F] = 8'h00;

        // 1. Assert processor reset
        pbin = 1'b1;
        #100;
        pbin = 1'b0;
        #600;

        // 2. Countdown sequence test: 3 -> 2 -> 1 -> 0
        physical_sw = 16'd3;
        wait_for_leds(16'd3);
        wait_for_leds(16'd2);
        wait_for_leds(16'd1);
        physical_sw = 16'd0;
        wait_for_leds(16'd0);
        #600;

        // 3. Mid-countdown FSM reset via pbnext
        physical_sw = 16'd5;
        wait_for_leds(16'd5);
        wait_for_leds(16'd4);
        physical_sw = 16'd0;
        pbnext      = 1'b1;
        wait_for_leds(16'd0);
        pbnext      = 1'b0;
        #600;

        if (errors == 0) begin
            $display("ALL TopLevelProcessor_tb TESTS PASSED (0 errors).");
        end else begin
            $display("TopLevelProcessor_tb COMPLETED WITH %0d ERROR(S).", errors);
        end
        $finish;
    end

endmodule
