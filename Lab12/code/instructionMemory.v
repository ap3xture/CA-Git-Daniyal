module instructionMemory #(parameter MEMFILE="program.mem", parameter WORDS=256)(
    input [31:0] instAddress,output [31:0] instruction);
    reg [31:0] memory[0:WORDS-1];
    initial $readmemh(MEMFILE,memory);
    assign instruction = (instAddress[1:0]==0 && instAddress[31:2]<WORDS) ? memory[instAddress[9:2]] : 32'h00000013;
endmodule
