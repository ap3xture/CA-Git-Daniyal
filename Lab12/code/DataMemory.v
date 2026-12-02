// 512 byte address space; 128 words, byte enables for SB/SH/SW.
module DataMemory(input clk,input MemWrite,MemRead,input [31:0] address,write_data,
    input [2:0] funct3,output reg [31:0] read_data);
    reg [31:0] memory[0:127];
    wire [6:0] idx=address[8:2];
    wire [4:0] shift={address[1:0],3'b000};
    wire [31:0] shifted=memory[idx] >> shift;
    always @* begin
        read_data=0;
        if(MemRead) case(funct3)
            3'b000: read_data={{24{shifted[7]}},shifted[7:0]};
            3'b001: if(!address[0]) read_data={{16{shifted[15]}},shifted[15:0]};
            3'b010: if(address[1:0]==0) read_data=memory[idx];
            3'b100: read_data={24'b0,shifted[7:0]};
            3'b101: if(!address[0]) read_data={16'b0,shifted[15:0]};
            default: read_data=0;
        endcase
    end
    always @(posedge clk) if(MemWrite) case(funct3)
        3'b000: case(address[1:0])
            0: memory[idx][7:0]<=write_data[7:0];
            1: memory[idx][15:8]<=write_data[7:0];
            2: memory[idx][23:16]<=write_data[7:0];
            3: memory[idx][31:24]<=write_data[7:0];
        endcase
        3'b001: if(!address[0]) begin
            if(address[1]) memory[idx][31:16]<=write_data[15:0];
            else memory[idx][15:0]<=write_data[15:0];
        end
        3'b010: if(address[1:0]==0) memory[idx]<=write_data;
        default: begin end
    endcase
endmodule
