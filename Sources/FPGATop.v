// Board top level (Basys 3). Divides the 100 MHz board clock down to 1 MHz for the processor,
// debounces the FSM reset button, and connects the switches and LEDs.
//   btnC = FSM reset button (read by the assembly program through memory-mapped I/O)
//   btnR = processor reset (restarts the program from address 0)
module FPGATop (
    input         clk,        // 100 MHz board clock
    input         btnC,
    input         btnR,
    input  [15:0] sw,
    output [15:0] led
);
    // 100 MHz / 100 = 1 MHz  (toggle every 50 input clocks)
    reg [5:0] count = 6'd0;
    reg slow_clk_raw = 1'b0;

    always @(posedge clk) begin
        if (count == 6'd49) begin
            count        <= 6'd0;
            slow_clk_raw <= ~slow_clk_raw;
        end else begin
            count <= count + 6'd1;
        end
    end

    wire clk_1mhz;
    BUFG clk_buf (.I(slow_clk_raw), .O(clk_1mhz));   // puts the 1 MHz clock on a global clock line

    wire reset_button;
    debouncer db (.clk(clk), .pbin(btnC), .pbout(reset_button));

    // PROGRAM = 1 -> Task 1 FSM demo,  PROGRAM = 2 -> Task 2b stack + new instructions demo
    TopLevelProcessor #(.PROGRAM(1)) cpu (
        .clk(clk_1mhz), .rst(btnR), .sw(sw), .btns({15'd0, reset_button}), .led(led)
    );
endmodule
