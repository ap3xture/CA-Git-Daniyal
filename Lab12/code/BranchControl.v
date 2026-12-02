module BranchControl(input Branch,input [2:0] funct3,input Zero,SignedLess,output reg BranchTaken);
    always @* begin
        BranchTaken=0;
        if(Branch) case(funct3)
            3'b000: BranchTaken=Zero;        // BEQ (base)
            3'b001: BranchTaken=~Zero;       // BNE (base)
            3'b100: BranchTaken=SignedLess;  // NEW: BLT
            3'b101: BranchTaken=~SignedLess; // NEW: BGE (includes equality)
            default: BranchTaken=0;
        endcase
    end
endmodule
