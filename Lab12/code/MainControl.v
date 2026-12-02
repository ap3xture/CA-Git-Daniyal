module MainControl(input [6:0] opcode, input [2:0] funct3, input [6:0] funct7,
    output reg RegWrite, MemRead, MemWrite, ALUSrc, MemtoReg, Branch, JAL, JALR,
    output reg [1:0] ALUOp);
    always @* begin
        RegWrite=0; MemRead=0; MemWrite=0; ALUSrc=0; MemtoReg=0;
        Branch=0; JAL=0; JALR=0; ALUOp=2'b00;
        case(opcode)
            7'b0110011: begin // register ALU: base Lab 9
                if ((funct7==7'b0000000) || (funct7==7'b0100000 && (funct3==0 || funct3==5))) begin
                    RegWrite=1; ALUOp=2'b10;
                end
            end
            7'b0010011: begin // immediate ALU including ADDI
                if ((funct3!=1 && funct3!=5) || funct7==0 || (funct3==5 && funct7==7'b0100000)) begin
                    RegWrite=1; ALUSrc=1; ALUOp=2'b10;
                end
            end
            7'b0000011: if(funct3==0 || funct3==1 || funct3==2 || funct3==4 || funct3==5) begin
                RegWrite=1; MemRead=1; MemtoReg=1; ALUSrc=1;
            end
            7'b0100011: if(funct3==0 || funct3==1 || funct3==2) begin MemWrite=1; ALUSrc=1; end
            7'b1100011: if(funct3==0 || funct3==1 || funct3==4 || funct3==5) begin
                Branch=1; ALUOp=2'b01; // NEW: BLT/BGE are valid branch types
            end
            7'b1101111: begin RegWrite=1; JAL=1; end
            7'b1100111: if(funct3==0) begin RegWrite=1; ALUSrc=1; JALR=1; end
            7'b0110111: begin RegWrite=1; ALUSrc=1; ALUOp=2'b11; end // NEW: LUI
            default: begin end
        endcase
    end
endmodule
