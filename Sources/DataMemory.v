// Data memory (Lab 8): 512 x 32-bit array, addresses 0-511.
// Asynchronous read, synchronous write.
module DataMemory (
    input         clk,
    input         MemWrite,
    input  [31:0] address,
    input  [31:0] write_data,
    output [31:0] read_data
);
    reg [31:0] mem [0:511];
    integer i;

    initial begin
        for (i = 0; i < 512; i = i + 1)
            mem[i] = 32'd0;
    end

    assign read_data = mem[address[8:0]];

    always @(posedge clk) begin
        if (MemWrite)
            mem[address[8:0]] <= write_data;
    end
endmodule
