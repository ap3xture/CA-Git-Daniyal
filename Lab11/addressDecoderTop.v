`timescale 1ns / 1ps

// =============================================================================
// Module: addressDecoderTop
// Description: Memory-mapped I/O and data memory subsystem.
//              Address Map:
//                0x000 - 0x1FF : Data RAM (128 x 32-bit words)
//                0x200         : 16-bit LED Output Register (Write)
//                0x300         : 16-bit Slide Switches (Read)
//                0x304         : 1-bit FSM Reset Pushbutton (Read)
// =============================================================================
module addressDecoderTop (
    input  wire        clk,
    input  wire        rst,
    input  wire [31:0] address,
    input  wire        readEnable,
    input  wire        writeEnable,
    input  wire [31:0] writeData,
    input  wire [15:0] switches,
    input  wire        button,
    output wire [31:0] readData,
    output reg  [15:0] leds
);

    wire        DataMemWrite;
    wire        DataMemRead;
    wire        LEDWrite;
    wire        SwitchReadEnable;
    wire [31:0] memReadData;
    wire [31:0] ioReadData;

    AddressDecoder u_decoder (
        .address          (address[9:0]),
        .readEnable       (readEnable),
        .writeEnable      (writeEnable),
        .DataMemWrite     (DataMemWrite),
        .DataMemRead      (DataMemRead),
        .LEDWrite         (LEDWrite),
        .SwitchReadEnable (SwitchReadEnable)
    );

    DataMemory u_dmem (
        .clk       (clk),
        .address   (address),
        .writedata (writeData),
        .memwrite  (DataMemWrite),
        .readdata  (memReadData)
    );

    // Memory-mapped LED output register (0x200)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            leds <= 16'h0000;
        end else if (LEDWrite) begin
            leds <= writeData[15:0];
        end
    end

    // Select between switches (0x300, addr[2]=0) and button (0x304, addr[2]=1)
    assign ioReadData = address[2] ? {31'd0, button} : {16'd0, switches};

    assign readData   = DataMemRead      ? memReadData :
                        SwitchReadEnable ? ioReadData  : 32'h0000_0000;

endmodule
