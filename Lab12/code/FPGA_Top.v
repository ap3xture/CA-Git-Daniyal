module FPGA_Top #(parameter MEMFILE="program.mem")(
    input clk,input btnC,input btnU,input [15:0] sw,output [15:0] led);
    wire cpu_clk,rst,soft_reset;
    wire [15:0] switches;
    Clock1MHz clockgen(clk,cpu_clk);
    InputInterface inputs(cpu_clk,btnC,btnU,sw,rst,soft_reset,switches);
    TopLevelProcessor #(.MEMFILE(MEMFILE)) cpu(.clk(cpu_clk),.rst(rst),.switches(switches),
        .reset_button(soft_reset),.leds(led),.PC(),.instruction(),.ALUResult(),.WriteBackData(),.LEDWrite(),.BranchTaken());
endmodule
