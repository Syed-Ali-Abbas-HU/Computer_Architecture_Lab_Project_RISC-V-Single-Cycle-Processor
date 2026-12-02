`timescale 1ns / 1ps
// Assembly-level test of the three extra instructions (PROGRAM = 5): lui, andi, blt.
module tb_ExtraInstructions;
    reg         clk = 0;
    reg         rst = 1;
    wire [15:0] led;

    TopLevelProcessor #(.PROGRAM(5)) dut (.clk(clk), .rst(rst), .sw(16'd0), .btns(16'd0), .led(led));

    always #500 clk = ~clk;
    initial #3000 rst = 0;

    integer errors = 0;
    task check;
        input [255:0] name;
        input [31:0]  actual;
        input [31:0]  expected;
        begin
            if (actual === expected) $display("PASS %0s = %h", name, actual);
            else begin $display("FAIL %0s = %h (expected %h)", name, actual, expected); errors = errors + 1; end
        end
    endtask

    initial begin
        #60000;   // the test program finishes after about 25 cycles
        check("lui  x5  ", dut.regfile.regs[5],  32'h12345000);
        check("lui  x7  ", dut.regfile.regs[7],  32'hFFFFF000);
        check("andi x8  ", dut.regfile.regs[8],  32'h000000F0);
        check("andi x9  ", dut.regfile.regs[9],  32'hFFFFFFF0);
        check("blt -5<3 taken      ", dut.regfile.regs[20], 32'd1);
        check("blt 3<-5 not taken  ", dut.regfile.regs[21], 32'd1);
        check("blt 3<3 not taken   ", dut.regfile.regs[22], 32'd1);
        check("ended at done loop  ", dut.regfile.regs[23], 32'd7);
        if (errors == 0) $display("ALL EXTRA-INSTRUCTION TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
