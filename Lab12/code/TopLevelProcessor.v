module TopLevelProcessor #(parameter MEMFILE="program.mem")(
    input clk,rst,input [15:0] switches,input reset_button,output [15:0] leds,
    output [31:0] PC,instruction,ALUResult,WriteBackData,output LEDWrite,BranchTaken);
    wire [31:0] PC_Next,PC_Plus4,Target,Imm,ReadData1,ReadData2,ALU_B,MemReadData;
    wire [31:0] pc_branch,pc_jump,wb_normal;
    wire RegWrite,MemRead,MemWrite,ALUSrc,MemtoReg,Branch,JAL,JALR,Zero,SignedLess;
    wire [1:0] ALUOp;
    wire [3:0] ALUControlSignal;
    wire [6:0] opcode=instruction[6:0];
    wire [2:0] funct3=instruction[14:12];
    wire [6:0] funct7=instruction[31:25];
    ProgramCounter pc_reg(clk,rst,PC_Next,PC);
    pcAdder pc_add(PC,PC_Plus4);
    instructionMemory #(.MEMFILE(MEMFILE)) imem(PC,instruction);
    immGen imm_gen(instruction,Imm);
    MainControl control(opcode,funct3,funct7,RegWrite,MemRead,MemWrite,ALUSrc,MemtoReg,Branch,JAL,JALR,ALUOp);
    RegisterFile rf(clk,rst,RegWrite,instruction[19:15],instruction[24:20],instruction[11:7],WriteBackData,ReadData1,ReadData2);
    ALUControl alu_ctrl(opcode,ALUOp,funct3,funct7,ALUControlSignal);
    mux2 alu_mux(ReadData2,Imm,ALUSrc,ALU_B);
    ALU_32bit alu(ReadData1,ALU_B,ALUControlSignal,ALUResult,Zero,SignedLess);
    BranchControl branch_ctrl(Branch,funct3,Zero,SignedLess,BranchTaken);
    branchAdder branch_add(PC,Imm,Target);
    mux2 pc_mux(PC_Plus4,Target,BranchTaken,pc_branch);
    mux2 jal_mux(pc_branch,Target,JAL,pc_jump);
    mux2 jalr_mux(pc_jump,{ALUResult[31:1],1'b0},JALR,PC_Next);
    MemorySystem memory(clk,rst,MemRead,MemWrite,ALUResult,ReadData2,funct3,switches,reset_button,MemReadData,leds,LEDWrite);
    mux2 mem_mux(ALUResult,MemReadData,MemtoReg,wb_normal);
    mux2 link_mux(wb_normal,PC_Plus4,JAL|JALR,WriteBackData);
endmodule
