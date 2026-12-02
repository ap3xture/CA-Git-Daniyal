module LEDInterface(input clk,rst,writeEnable,input [31:0] writeData,output reg [15:0] leds);
    always @(posedge clk) if(rst) leds<=16'b0; else if(writeEnable) leds<=writeData[15:0];
endmodule
