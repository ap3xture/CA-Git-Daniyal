`timescale 1ns / 1ps

// =============================================================================
// Testbench: PCUpdate_tb
// Description: Self-checking testbench for Task 1 PC update datapath modules
//              (ProgramCounter, pcAdder, branchAdder, mux2, immGen).
// =============================================================================
module PCUpdate_tb;

    reg         clk         = 1'b0;
    reg         rst         = 1'b0;
    reg         PCSrc       = 1'b0;
    reg  [31:0] instruction = 32'h0000_0000;

    wire [31:0] PC;
    wire [31:0] PC_next;
    wire [31:0] PC_plus4;
    wire [31:0] branch_target;
    wire [31:0] imm;

    integer errors = 0;

    // -------------------------------------------------------------------------
    // DUT Instantiations
    // -------------------------------------------------------------------------
    ProgramCounter u_pc_reg (
        .clk    (clk),
        .rst    (rst),
        .PC_in  (PC_next),
        .PC_out (PC)
    );

    pcAdder u_pc_add (
        .PC       (PC),
        .PC_plus4 (PC_plus4)
    );

    branchAdder u_br_add (
        .PC            (PC),
        .imm           (imm),
        .branch_target (branch_target)
    );

    mux2 u_pc_mux (
        .in0 (PC_plus4),
        .in1 (branch_target),
        .sel (PCSrc),
        .out (PC_next)
    );

    immGen u_imm_gen (
        .instruction (instruction),
        .imm         (imm)
    );

    // 100 MHz clock (10 ns period)
    always #5 clk = ~clk;

    task check_value;
        input [31:0] actual;
        input [31:0] expected;
        input [8*24-1:0] label;
        begin
            if (actual !== expected) begin
                $display("[FAIL] %0s: expected 0x%08h, got 0x%08h at %0t ns",
                         label, expected, actual, $time);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        // 1. Asynchronous reset check
        rst = 1'b1;
        #12;
        check_value(PC, 32'd0, "Reset PC");
        rst = 1'b0;

        // 2. Sequential PC increments (PCSrc = 0)
        #10; check_value(PC, 32'd4,  "Seq PC +4");
        #10; check_value(PC, 32'd8,  "Seq PC +8");
        #10; check_value(PC, 32'd12, "Seq PC +12");

        // 3. Branch target checks (PCSrc = 1)
        // beq x0, x0, +16 -> imm = 8, target = 12 + 16 = 28
        instruction = 32'h0000_0863;
        PCSrc       = 1'b1;
        #10; check_value(PC, 32'd28, "Forward Branch");

        // beq x0, x0, -8 -> imm = -4, target = 28 - 8 = 20
        instruction = 32'hfe00_0ce3;
        #10; check_value(PC, 32'd20, "Backward Branch");

        // Resume sequential execution
        PCSrc = 1'b0;
        #10; check_value(PC, 32'd24, "Resume Seq");

        // 4. Signed immediate generation checks
        instruction = 32'hffb0_0093; #10; check_value(imm, -32'sd5,  "I-type ADDI -5");
        instruction = 32'h0081_2083; #10; check_value(imm,  32'd8,   "I-type LW +8");
        instruction = 32'hfe11_2e23; #10; check_value(imm, -32'sd4,  "S-type SW -4");
        instruction = 32'h0611_2223; #10; check_value(imm,  32'd100, "S-type SW +100");
        instruction = 32'h00c0_00ef; #10; check_value(imm,  32'd6,   "J-type JAL +12");

        if (errors == 0) begin
            $display("ALL PCUpdate_tb TESTS PASSED (0 errors).");
        end else begin
            $display("PCUpdate_tb COMPLETED WITH %0d ERROR(S).", errors);
        end
        $finish;
    end

endmodule
