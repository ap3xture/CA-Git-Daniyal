module ALUControl(input [6:0] opcode,input [1:0] ALUOp,input [2:0] funct3,
    input [6:0] funct7,output reg [3:0] ALUControlSignal);
    always @* begin
        ALUControlSignal=4'h2;
        case(ALUOp)
            2'b00: ALUControlSignal=4'h2; // ADD/address calculation
            2'b01: ALUControlSignal=4'h6; // subtract for branch equality
            2'b11: ALUControlSignal=4'h3; // NEW: LUI, pass immediate B
            2'b10: case(funct3)
                3'b000: ALUControlSignal=(opcode==7'b0110011 && funct7==7'b0100000)?4'h6:4'h2;
                3'b001: ALUControlSignal=4'h8;
                3'b010: ALUControlSignal=4'h7;
                3'b011: ALUControlSignal=4'hb;
                3'b100: ALUControlSignal=4'ha;
                3'b101: ALUControlSignal=(funct7==7'b0100000)?4'hc:4'h9;
                3'b110: ALUControlSignal=4'h1;
                3'b111: ALUControlSignal=4'h0;
                default: ALUControlSignal=4'h2;
            endcase
            default: ALUControlSignal=4'h2;
        endcase
    end
endmodule
