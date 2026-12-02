`timescale 1ns / 1ps
// Task 2a program (short-delay version, PROGRAM = 4).
// LEDs show sum(1..n) for n = 1..15 (triangular numbers), then n wraps back to 1:
//   1 3 6 10 15 21 28 36 45 55 66 78 91 105 120 1 3 ...
// Also checks that the stack pointer (x2) and the saved registers x8, x9 are restored
// after the procedure call.
module tb_Task2_Stack;
    reg         clk = 0;
    reg         rst = 1;
    reg  [15:0] sw = 16'd0;
    reg  [15:0] btns = 16'd0;
    wire [15:0] led;

    TopLevelProcessor #(.PROGRAM(4)) dut (.clk(clk), .rst(rst), .sw(sw), .btns(btns), .led(led));

    always #500 clk = ~clk;                     // 1 MHz clock

    initial #3000 rst = 0;

    always @(led) $display("t=%0t ps  LED = %0d", $time, led);

    initial begin
        #5000000; $display("FAIL: timeout"); $finish;
    end

    initial begin
        wait (rst == 0);
        wait (led == 1);
        wait (led == 3);
        // main's counter n (x8) must still be 2, x9 must still be 85, sp (x2) back at 256
        if (dut.regfile.regs[8] == 2 && dut.regfile.regs[9] == 85 && dut.regfile.regs[2] == 256)
            $display("PASS: sp, x8 and x9 restored after the procedure call");
        else
            $display("FAIL: x8=%0d x9=%0d x2=%0d", dut.regfile.regs[8], dut.regfile.regs[9], dut.regfile.regs[2]);
        wait (led == 6);
        wait (led == 10);
        wait (led == 15);
        wait (led == 21);
        wait (led == 28);
        wait (led == 36);
        wait (led == 45);
        wait (led == 55);
        wait (led == 66);
        wait (led == 78);
        wait (led == 91);
        wait (led == 105);
        wait (led == 120);
        wait (led == 1);                        // andi wrapped n back to 0 and the program restarted at 1
        wait (led == 3);
        $display("PASS: LED sequence 1,3,6,...,120 and wrap-around verified");
        $finish;
    end
endmodule
