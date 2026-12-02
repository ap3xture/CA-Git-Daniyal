// Dedicated clock generation only, NOT a program-delay circuit.
// Basys3 100 MHz / (2*50) = 1 MHz. A BUFG distributes the divided clock.
module Clock1MHz(input clk100,output clk1);
    reg [5:0] count=0;
    reg divided=0;
    always @(posedge clk100) begin
        if(count==6'd49) begin count<=0; divided<=~divided; end
        else count<=count+1'b1;
    end
`ifdef SYNTHESIS
    BUFG clock_buffer(.I(divided),.O(clk1));
`else
    assign clk1=divided;
`endif
endmodule
