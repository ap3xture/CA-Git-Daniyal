// Lab 8 numeric byte ranges: RAM 0x000-0x1ff, LEDs 0x200-0x2ff,
// switches 0x300-0x3ff. Reserve 0x304 for the Lab 10 reset input.
module AddressDecoder(input [31:0] address,input readEnable,writeEnable,input [2:0] funct3,
    output DataMemWrite,DataMemRead,LEDWrite,SwitchReadEnable,ResetReadEnable);
    wire [9:0] local_addr=address[9:0];
    wire word_aligned=(address[1:0]==0);
    assign DataMemWrite=writeEnable && local_addr<10'h200;
    assign DataMemRead=readEnable && local_addr<10'h200;
    assign LEDWrite=writeEnable && local_addr>=10'h200 && local_addr<10'h300 && word_aligned && funct3==3'b010;
    assign SwitchReadEnable=readEnable && local_addr>=10'h300 && local_addr!=10'h304 && word_aligned && funct3==3'b010;
    assign ResetReadEnable=readEnable && local_addr==10'h304 && funct3==3'b010;
endmodule
