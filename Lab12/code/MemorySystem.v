module MemorySystem(input clk,rst,MemRead,MemWrite,input [31:0] address,write_data,
    input [2:0] funct3,input [15:0] switches,input reset_button,
    output [31:0] read_data,output [15:0] leds,output LEDWrite);
    wire dm_w,dm_r,sw_r,reset_r,led_w;
    wire [31:0] mem_out;
    AddressDecoder decoder(address,MemRead,MemWrite,funct3,dm_w,dm_r,led_w,sw_r,reset_r);
    assign LEDWrite=led_w & ~rst;
    DataMemory ram(clk,dm_w & ~rst,dm_r,address,write_data,funct3,mem_out);
    LEDInterface ledreg(clk,rst,LEDWrite,write_data,leds);
    assign read_data=sw_r?{16'b0,switches}:reset_r?{31'b0,reset_button}:dm_r?mem_out:32'b0;
endmodule
