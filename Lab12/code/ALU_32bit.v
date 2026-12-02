module ALU_32bit(input [31:0] A,B,input [3:0] ALUControl,
    output reg [31:0] Result,output Zero,output SignedLess);
    // Compare operands directly, not just the sign of A-B (overflow hazard).
    assign SignedLess = ($signed(A) < $signed(B)); // NEW: BLT/BGE
    assign Zero = (Result == 32'b0);
    always @* begin
        case(ALUControl)
            4'h0: Result=A & B;
            4'h1: Result=A | B;
            4'h2: Result=A + B;
            4'h3: Result=B; // NEW: LUI
            4'h6: Result=A - B;
            4'h7: Result={31'b0,SignedLess};
            4'h8: Result=A << B[4:0];
            4'h9: Result=A >> B[4:0];
            4'ha: Result=A ^ B;
            4'hb: Result={31'b0,(A < B)};
            4'hc: Result=$signed(A) >>> B[4:0];
            default: Result=32'b0;
        endcase
    end
endmodule
