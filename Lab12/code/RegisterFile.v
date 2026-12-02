module RegisterFile(input clk,rst,WriteEnable,input [4:0] rs1,rs2,rd,
    input [31:0] WriteData,output [31:0] ReadData1,ReadData2);
    reg [31:0] registers[0:31];
    integer i;
    assign ReadData1 = (rs1==0)?32'b0:registers[rs1];
    assign ReadData2 = (rs2==0)?32'b0:registers[rs2];
    always @(posedge clk) begin
        if(rst) for(i=0;i<32;i=i+1) registers[i]<=0;
        else if(WriteEnable && rd!=0) registers[rd]<=WriteData;
    end
endmodule
