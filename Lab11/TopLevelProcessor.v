`timescale 1ns / 1ps

// =============================================================================
// Module: TopLevelProcessor
// Description: Top-level single-cycle RV32I RISC-V processor for FPGA
//              deployment with debounced buttons, clock divider, and
//              memory-mapped switch/LED I/O.
// =============================================================================
module TopLevelProcessor #(
    parameter integer DEBOUNCE_MAX = 1_000_000,
    parameter integer CLK_DIV      = 50        // 100 MHz / (2 * 50) = 1 MHz
) (
    input  wire        clk,           // Board clock (100 MHz)
    input  wire        pbin,          // Center button: Processor reset
    input  wire        pbnext,        // Up button: FSM reset (MMIO 0x304)
    input  wire [15:0] physical_sw,   // 16 slide switches (MMIO 0x300)
    output wire [15:0] physical_leds  // 16 LEDs (MMIO 0x200)
);

    // -------------------------------------------------------------------------
    // Pushbutton Debouncing & Clock Generation
    // -------------------------------------------------------------------------
    wire rst;
    wire fsm_reset;

    debouncer #(.DEBOUNCE_MAX(DEBOUNCE_MAX)) db_rst (
        .clk   (clk),
        .pbin  (pbin),
        .pbout (rst)
    );

    debouncer #(.DEBOUNCE_MAX(DEBOUNCE_MAX)) db_next (
        .clk   (clk),
        .pbin  (pbnext),
        .pbout (fsm_reset)
    );

    reg [6:0] div_count = 7'd0;
    reg       cpu_clk   = 1'b0;

    always @(posedge clk) begin
        if (div_count == CLK_DIV - 1) begin
            div_count <= 7'd0;
            cpu_clk   <= ~cpu_clk;
        end else begin
            div_count <= div_count + 7'd1;
        end
    end

    // -------------------------------------------------------------------------
    // Internal Datapath & Control Signals
    // -------------------------------------------------------------------------
    wire [31:0] PC, PC_next, PC_plus4, branch_target, PC_branch, jalr_target;
    wire [31:0] instruction, imm;
    wire [31:0] ReadData1, ReadData2, ALU_B, ALUResult;
    wire [31:0] MemReadData, ResultData, WriteBack;

    wire        Zero, PCSrc;
    wire        RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg;
    wire        Branch, Jump, Jalr;
    wire [1:0]  ALUOp;
    wire [3:0]  ALUCtrl;

    // -------------------------------------------------------------------------
    // Instruction Fetch (IF) Stage
    // -------------------------------------------------------------------------
    ProgramCounter pc_reg (
        .clk    (cpu_clk),
        .rst    (rst),
        .PC_in  (PC_next),
        .PC_out (PC)
    );

    pcAdder pc_add (
        .PC       (PC),
        .PC_plus4 (PC_plus4)
    );

    branchAdder br_add (
        .PC            (PC),
        .imm           (imm),
        .branch_target (branch_target)
    );

    BranchControl br_ctrl (
        .Branch (Branch),
        .Jump   (Jump),
        .funct3 (instruction[14:12]),
        .Zero   (Zero),
        .PCSrc  (PCSrc)
    );

    mux2 pc_mux (
        .in0 (PC_plus4),
        .in1 (branch_target),
        .sel (PCSrc),
        .out (PC_branch)
    );

    // Clear LSB per RISC-V JALR specification
    assign jalr_target = {ALUResult[31:1], 1'b0};

    mux2 jalr_mux (
        .in0 (PC_branch),
        .in1 (jalr_target),
        .sel (Jalr),
        .out (PC_next)
    );

    instructionMemory imem (
        .instAddress (PC),
        .instruction (instruction)
    );

    // -------------------------------------------------------------------------
    // Instruction Decode (ID) Stage
    // -------------------------------------------------------------------------
    MainControl main_ctrl (
        .opcode   (instruction[6:0]),
        .RegWrite (RegWrite),
        .ALUOp    (ALUOp),
        .MemRead  (MemRead),
        .MemWrite (MemWrite),
        .ALUSrc   (ALUSrc),
        .MemtoReg (MemtoReg),
        .Branch   (Branch),
        .Jump     (Jump),
        .Jalr     (Jalr)
    );

    ALUControl alu_ctrl (
        .ALUOp      (ALUOp),
        .funct3     (instruction[14:12]),
        .funct7     (instruction[31:25]),
        .ALUControl (ALUCtrl)
    );

    RegisterFile rf (
        .clk         (cpu_clk),
        .rst         (rst),
        .WriteEnable (RegWrite),
        .rs1         (instruction[19:15]),
        .rs2         (instruction[24:20]),
        .rd          (instruction[11:7]),
        .WriteData   (WriteBack),
        .ReadData1   (ReadData1),
        .ReadData2   (ReadData2)
    );

    immGen imm_gen (
        .instruction (instruction),
        .imm         (imm)
    );

    // -------------------------------------------------------------------------
    // Execute (EX) Stage
    // -------------------------------------------------------------------------
    mux2 alu_mux (
        .in0 (ReadData2),
        .in1 (imm),
        .sel (ALUSrc),
        .out (ALU_B)
    );

    ALU alu (
        .A          (ReadData1),
        .B          (ALU_B),
        .ALUControl (ALUCtrl),
        .ALUResult  (ALUResult),
        .Zero       (Zero)
    );

    // -------------------------------------------------------------------------
    // Memory (MEM) Stage
    // -------------------------------------------------------------------------
    addressDecoderTop mem_sys (
        .clk         (cpu_clk),
        .rst         (rst),
        .address     (ALUResult),
        .readEnable  (MemRead),
        .writeEnable (MemWrite),
        .writeData   (ReadData2),
        .switches    (physical_sw),
        .button      (fsm_reset),
        .readData    (MemReadData),
        .leds        (physical_leds)
    );

    // -------------------------------------------------------------------------
    // Write Back (WB) Stage
    // -------------------------------------------------------------------------
    mux2 wb_mux (
        .in0 (ALUResult),
        .in1 (MemReadData),
        .sel (MemtoReg),
        .out (ResultData)
    );

    mux2 link_mux (
        .in0 (ResultData),
        .in1 (PC_plus4),
        .sel (Jump | Jalr),
        .out (WriteBack)
    );

endmodule
