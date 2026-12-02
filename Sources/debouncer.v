// Button debouncer (Lab 5). The output only follows the input after the input
// has stayed different for 10 ms (1,000,000 cycles of the 100 MHz clock).
module debouncer (
    input      clk,
    input      pbin,
    output reg pbout
);
    reg [19:0] count = 20'd0;
    initial pbout = 1'b0;

    always @(posedge clk) begin
        if (pbin == pbout) begin
            count <= 20'd0;
        end else begin
            if (count == 20'd999999) begin
                pbout <= pbin;
                count <= 20'd0;
            end else begin
                count <= count + 20'd1;
            end
        end
    end
endmodule
