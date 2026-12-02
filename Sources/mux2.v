// 2-to-1 multiplexer, 32 bits wide: sel = 0 -> a, sel = 1 -> b
module mux2 (
    input  [31:0] a,
    input  [31:0] b,
    input         sel,
    output [31:0] y
);
    assign y = (sel == 1'b0) ? a : b;
endmodule
