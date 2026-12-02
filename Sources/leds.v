// Switch / button input interface (Lab 5 "leds" module, same port list).
// A load from the switch region returns:
//   memAddress[0] = 0 (address 768) : the 16 switches
//   memAddress[0] = 1 (address 769) : the 16 buttons (btns[0] = FSM reset button)
module leds (
    input             clk,
    input             rst,
    input      [15:0] btns,
    input      [31:0] writeData,     // not to be written
    input             writeEnable,   // not to be used
    input             readEnable,
    input      [29:0] memAddress,
    input      [15:0] switches,
    output reg [31:0] readData
);
    always @(*) begin
        if (readEnable) begin
            if (memAddress[0] == 1'b0)
                readData = {16'd0, switches};
            else
                readData = {16'd0, btns};
        end else begin
            readData = 32'd0;
        end
    end
endmodule
