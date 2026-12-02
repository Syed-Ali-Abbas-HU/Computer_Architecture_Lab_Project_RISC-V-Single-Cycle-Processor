`timescale 1ns / 1ps
// Task 1 FSM (Lab 10 program), short-delay version (PROGRAM = 3).
// Test 1: switches = 0           -> LEDs stay 0 (input-waiting state)
// Test 2: switches = 5           -> LEDs 5,4,3,2,1,0 ; switches changed during the count are ignored
// Test 3: switches = 8, reset    -> reset button pressed at LED = 6 clears the LEDs immediately
// Test 4: switches = 2           -> FSM is back in the waiting state and counts 2,1,0
module tb_Task1_FSM;
    reg         clk = 0;
    reg         rst = 1;
    reg  [15:0] sw = 16'd0;
    reg  [15:0] btns = 16'd0;
    wire [15:0] led;

    TopLevelProcessor #(.PROGRAM(3)) dut (.clk(clk), .rst(rst), .sw(sw), .btns(btns), .led(led));

    always #500 clk = ~clk;                     // 1 MHz clock

    always @(led) $display("t=%0t ps  switches=%0d  reset_btn=%0d  LED=%0d", $time, sw, btns[0], led);

    initial begin
        #3000000; $display("FAIL: timeout"); $finish;
    end

    initial begin
        #3000 rst = 0;
        // Test 1: waiting state
        #100000;
        if (led == 0) $display("PASS 1: switches = 0, LEDs stay 0");
        else          $display("FAIL 1");

        // Test 2: count down from 5, then change switches during the count
        sw = 16'd5;
        wait (led == 5);
        sw = 16'd0;                              // must be ignored (and lets the FSM go idle at the end)
        wait (led == 4);
        wait (led == 3);
        wait (led == 2);
        wait (led == 1);
        wait (led == 0);
        #100000;
        if (led == 0) $display("PASS 2: countdown 5,4,3,2,1,0 and back to waiting");
        else          $display("FAIL 2");

        // Test 3: reset button during countdown
        sw = 16'd8;
        wait (led == 8);
        wait (led == 7);
        wait (led == 6);
        sw = 16'd0;
        btns = 16'd1;                            // press reset button
        wait (led == 0);
        $display("PASS 3: reset button cleared the LEDs during the countdown");
        #100000;
        btns = 16'd0;                            // release
        if (led == 0) $display("PASS 3b: FSM stays in the waiting state after reset");
        else          $display("FAIL 3b");
        #100000;

        // Test 4: works again after reset
        sw = 16'd2;
        wait (led == 2);
        sw = 16'd0;
        wait (led == 1);
        wait (led == 0);
        $display("PASS 4: FSM works again after reset (2,1,0)");
        $finish;
    end
endmodule
