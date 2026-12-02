// immGen already inserts the low zero bit for B- and J-type offsets.
module branchAdder(input [31:0] PC, input [31:0] Imm, output [31:0] BranchTarget);
    assign BranchTarget = PC + Imm;
endmodule
