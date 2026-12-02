// Instruction memory (Lab 10): byte-organised, 256 bytes = 64 instructions, little-endian.
// The program is chosen with the PROGRAM parameter:
//   1 = Task 1 FSM (FPGA)    2 = Task 2a/2b program (FPGA)
//   3 = Task 1 FSM (simulation, short delays)   4 = Task 2a (simulation, short delay)
//   5 = assembly test of the three extra instructions (simulation only)
module instructionMemory #(
    parameter OPERAND_LENGTH = 31,
    parameter PROGRAM = 1
)(
    input  [OPERAND_LENGTH:0] instAddress,
    output reg [31:0] instruction
);
    reg [7:0] memory [0:255];
    integer j;

    // store one 32-bit instruction word at word number 'index' (little-endian bytes)
    task store;
        input [5:0]  index;
        input [31:0] word;
        begin
            memory[{index, 2'b00}] = word[7:0];
            memory[{index, 2'b01}] = word[15:8];
            memory[{index, 2'b10}] = word[23:16];
            memory[{index, 2'b11}] = word[31:24];
        end
    endtask

    initial begin
        for (j = 0; j < 64; j = j + 1)
            store(j, 32'h00000013);          // fill with nop (addi x0, x0, 0)

        if (PROGRAM == 1) begin   // Task 1 - Lab 10 FSM (FPGA delays)
            store(0, 32'h10000113);   // addi x2, x0, 256
            store(1, 32'h20002023);   // sw x0, 512(x0)
            store(2, 32'h30002503);   // lw x10, 768(x0)
            store(3, 32'hfe050ee3);   // beq x10, x0, wait
            store(4, 32'h20a02023);   // sw x10, 512(x0)
            store(5, 32'h008000ef);   // jal x1, countdown
            store(6, 32'hff1ff06f);   // jal x0, wait
            store(7, 32'hff810113);   // addi x2, x2, -8
            store(8, 32'h00112223);   // sw x1, 4(x2)
            store(9, 32'h00812023);   // sw x8, 0(x2)
            store(10, 32'h00050413);   // addi x8, x10, 0
            store(11, 32'h02c000ef);   // jal x1, delay
            store(12, 32'h00051a63);   // bne x10, x0, cd_reset
            store(13, 32'hfff40413);   // addi x8, x8, -1
            store(14, 32'h20802023);   // sw x8, 512(x0)
            store(15, 32'hfe0418e3);   // bne x8, x0, cd_loop
            store(16, 32'h0080006f);   // jal x0, cd_done
            store(17, 32'h20002023);   // sw x0, 512(x0)
            store(18, 32'h00012403);   // lw x8, 0(x2)
            store(19, 32'h00412083);   // lw x1, 4(x2)
            store(20, 32'h00810113);   // addi x2, x2, 8
            store(21, 32'h00008067);   // jalr x0, 0(x1)
            store(22, 32'h03100313);   // addi x6, x0, 49
            store(23, 32'h00a00393);   // addi x7, x0, 10
            store(24, 32'h00731333);   // sll x6, x6, x7
            store(25, 32'h30102383);   // lw x7, 769(x0)
            store(26, 32'h00039a63);   // bne x7, x0, dl_pressed
            store(27, 32'hfff30313);   // addi x6, x6, -1
            store(28, 32'hfe031ae3);   // bne x6, x0, dl_loop
            store(29, 32'h00000513);   // addi x10, x0, 0
            store(30, 32'h00008067);   // jalr x0, 0(x1)
            store(31, 32'h00100513);   // addi x10, x0, 1
            store(32, 32'h00008067);   // jalr x0, 0(x1)
        end
        if (PROGRAM == 2) begin   // Task 2a/2b - stack + lui/andi/blt (FPGA delay)
            store(0, 32'h10000113);   // addi x2, x0, 256
            store(1, 32'h05500493);   // addi x9, x0, 85
            store(2, 32'h00100413);   // addi x8, x0, 1
            store(3, 32'h00040513);   // addi x10, x8, 0
            store(4, 32'h028000ef);   // jal x1, sumto
            store(5, 32'h20a02023);   // sw x10, 512(x0)
            store(6, 32'h0003d337);   // lui x6, 61
            store(7, 32'hfff30313);   // addi x6, x6, -1
            store(8, 32'hfe031ee3);   // bne x6, x0, dly
            store(9, 32'h00140413);   // addi x8, x8, 1
            store(10, 32'h00f47413);   // andi x8, x8, 15
            store(11, 32'hfe0410e3);   // bne x8, x0, loop
            store(12, 32'h00100413);   // addi x8, x0, 1
            store(13, 32'hfd9ff06f);   // jal x0, loop
            store(14, 32'hff410113);   // addi x2, x2, -12
            store(15, 32'h00112423);   // sw x1, 8(x2)
            store(16, 32'h00812223);   // sw x8, 4(x2)
            store(17, 32'h00912023);   // sw x9, 0(x2)
            store(18, 32'h00000413);   // addi x8, x0, 0
            store(19, 32'h00100493);   // addi x9, x0, 1
            store(20, 32'h00150393);   // addi x7, x10, 1
            store(21, 32'h00940433);   // add x8, x8, x9
            store(22, 32'h00148493);   // addi x9, x9, 1
            store(23, 32'hfe74cce3);   // blt x9, x7, sloop
            store(24, 32'h00040513);   // addi x10, x8, 0
            store(25, 32'h00012483);   // lw x9, 0(x2)
            store(26, 32'h00412403);   // lw x8, 4(x2)
            store(27, 32'h00812083);   // lw x1, 8(x2)
            store(28, 32'h00c10113);   // addi x2, x2, 12
            store(29, 32'h00008067);   // jalr x0, 0(x1)
        end
        if (PROGRAM == 3) begin   // Task 1 - Lab 10 FSM (short delays for simulation)
            store(0, 32'h10000113);   // addi x2, x0, 256
            store(1, 32'h20002023);   // sw x0, 512(x0)
            store(2, 32'h30002503);   // lw x10, 768(x0)
            store(3, 32'hfe050ee3);   // beq x10, x0, wait
            store(4, 32'h20a02023);   // sw x10, 512(x0)
            store(5, 32'h008000ef);   // jal x1, countdown
            store(6, 32'hff1ff06f);   // jal x0, wait
            store(7, 32'hff810113);   // addi x2, x2, -8
            store(8, 32'h00112223);   // sw x1, 4(x2)
            store(9, 32'h00812023);   // sw x8, 0(x2)
            store(10, 32'h00050413);   // addi x8, x10, 0
            store(11, 32'h02c000ef);   // jal x1, delay
            store(12, 32'h00051a63);   // bne x10, x0, cd_reset
            store(13, 32'hfff40413);   // addi x8, x8, -1
            store(14, 32'h20802023);   // sw x8, 512(x0)
            store(15, 32'hfe0418e3);   // bne x8, x0, cd_loop
            store(16, 32'h0080006f);   // jal x0, cd_done
            store(17, 32'h20002023);   // sw x0, 512(x0)
            store(18, 32'h00012403);   // lw x8, 0(x2)
            store(19, 32'h00412083);   // lw x1, 4(x2)
            store(20, 32'h00810113);   // addi x2, x2, 8
            store(21, 32'h00008067);   // jalr x0, 0(x1)
            store(22, 32'h00200313);   // addi x6, x0, 2
            store(23, 32'h00000393);   // addi x7, x0, 0
            store(24, 32'h00731333);   // sll x6, x6, x7
            store(25, 32'h30102383);   // lw x7, 769(x0)
            store(26, 32'h00039a63);   // bne x7, x0, dl_pressed
            store(27, 32'hfff30313);   // addi x6, x6, -1
            store(28, 32'hfe031ae3);   // bne x6, x0, dl_loop
            store(29, 32'h00000513);   // addi x10, x0, 0
            store(30, 32'h00008067);   // jalr x0, 0(x1)
            store(31, 32'h00100513);   // addi x10, x0, 1
            store(32, 32'h00008067);   // jalr x0, 0(x1)
        end
        if (PROGRAM == 4) begin   // Task 2a - stack + lui/andi/blt (short delay for simulation)
            store(0, 32'h10000113);   // addi x2, x0, 256
            store(1, 32'h05500493);   // addi x9, x0, 85
            store(2, 32'h00100413);   // addi x8, x0, 1
            store(3, 32'h00040513);   // addi x10, x8, 0
            store(4, 32'h028000ef);   // jal x1, sumto
            store(5, 32'h20a02023);   // sw x10, 512(x0)
            store(6, 32'h00300313);   // addi x6, x0, 3
            store(7, 32'hfff30313);   // addi x6, x6, -1
            store(8, 32'hfe031ee3);   // bne x6, x0, dly
            store(9, 32'h00140413);   // addi x8, x8, 1
            store(10, 32'h00f47413);   // andi x8, x8, 15
            store(11, 32'hfe0410e3);   // bne x8, x0, loop
            store(12, 32'h00100413);   // addi x8, x0, 1
            store(13, 32'hfd9ff06f);   // jal x0, loop
            store(14, 32'hff410113);   // addi x2, x2, -12
            store(15, 32'h00112423);   // sw x1, 8(x2)
            store(16, 32'h00812223);   // sw x8, 4(x2)
            store(17, 32'h00912023);   // sw x9, 0(x2)
            store(18, 32'h00000413);   // addi x8, x0, 0
            store(19, 32'h00100493);   // addi x9, x0, 1
            store(20, 32'h00150393);   // addi x7, x10, 1
            store(21, 32'h00940433);   // add x8, x8, x9
            store(22, 32'h00148493);   // addi x9, x9, 1
            store(23, 32'hfe74cce3);   // blt x9, x7, sloop
            store(24, 32'h00040513);   // addi x10, x8, 0
            store(25, 32'h00012483);   // lw x9, 0(x2)
            store(26, 32'h00412403);   // lw x8, 4(x2)
            store(27, 32'h00812083);   // lw x1, 8(x2)
            store(28, 32'h00c10113);   // addi x2, x2, 12
            store(29, 32'h00008067);   // jalr x0, 0(x1)
        end
        if (PROGRAM == 5) begin   // Assembly test of lui, andi, blt (simulation only)
            store(0, 32'h123452b7);   // lui x5, 0x12345
            store(1, 32'hfff00313);   // addi x6, x0, -1
            store(2, 32'hfffff3b7);   // lui x7, 0xFFFFF
            store(3, 32'h0f037413);   // andi x8, x6, 240
            store(4, 32'hff037493);   // andi x9, x6, -16
            store(5, 32'hffb00593);   // addi x11, x0, -5
            store(6, 32'h00300613);   // addi x12, x0, 3
            store(7, 32'h00000a13);   // addi x20, x0, 0
            store(8, 32'h00c5c463);   // blt x11, x12, b1
            store(9, 32'h0080006f);   // jal x0, b1done
            store(10, 32'h00100a13);   // addi x20, x0, 1
            store(11, 32'h00100a93);   // addi x21, x0, 1
            store(12, 32'h00b64463);   // blt x12, x11, b2
            store(13, 32'h0080006f);   // jal x0, b2done
            store(14, 32'h00000a93);   // addi x21, x0, 0
            store(15, 32'h00100b13);   // addi x22, x0, 1
            store(16, 32'h00c64463);   // blt x12, x12, b3
            store(17, 32'h0080006f);   // jal x0, b3done
            store(18, 32'h00000b13);   // addi x22, x0, 0
            store(19, 32'h00700b93);   // addi x23, x0, 7
            store(20, 32'h0000006f);   // jal x0, done
        end
    end

    always @(*) begin
        instruction = {memory[{instAddress[7:2], 2'b11}], memory[{instAddress[7:2], 2'b10}],
                       memory[{instAddress[7:2], 2'b01}], memory[{instAddress[7:2], 2'b00}]};
    end
endmodule
