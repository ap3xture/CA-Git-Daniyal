// Input synchronizers. Reset-button assertion is fast; release is debounced.
// Replace these with the course-provided Lab 5 interfaces if required.
module InputInterface(input clk,input btnC,btnU,input [15:0] sw,
    output rst,output reg soft_reset=0,output reg [15:0] switches=0);
    (* ASYNC_REG="TRUE" *) reg [2:0] hard_pipe=3'b111;
    (* ASYNC_REG="TRUE" *) reg [1:0] soft_pipe=0;
    (* ASYNC_REG="TRUE" *) reg [15:0] sw_meta=0;
    reg [10:0] release_count=0;
    assign rst=hard_pipe[2];
    always @(posedge clk) begin
        hard_pipe<={hard_pipe[1:0],btnC};
        soft_pipe<={soft_pipe[0],btnU};
        sw_meta<=sw; switches<=sw_meta;
        if(soft_pipe[1]) begin soft_reset<=1; release_count<=0; end
        else if(soft_reset) begin
            if(release_count==11'd1999) begin soft_reset<=0; release_count<=0; end
            else release_count<=release_count+1'b1;
        end
    end
endmodule
