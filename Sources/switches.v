// LED output interface (Lab 5 "switches" module, same port list).
// A store to the LED address saves the low 16 bits of writeData in a register
// that drives the board LEDs.
module switches (
    input             clk,
    input             rst,
    input      [31:0] writeData,
    input             writeEnable,
    input             readEnable,
    input      [29:0] memAddress,
    output reg [31:0] readData = 0,   // not to be read
    output reg [15:0] leds
);
    initial leds = 16'd0;

    always @(posedge clk) begin
        if (rst)
            leds <= 16'd0;
        else if (writeEnable)
            leds <= writeData[15:0];
    end
endmodule
