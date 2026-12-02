// Single-cycle RV32I processor (integrated datapath, Lab 11 + course project).
//
// Memory map (Lab 8):
//   0   - 511  : data memory (the stack lives here; sp starts at 256)
//   512 - 767  : LEDs      (sw to 512)
//   768 - 1023 : switches  (lw from 768), reset button (lw from 769)
//
// Base instructions : add sub sll srl and or xor | addi | lw sw | beq bne | jal jalr
// EXTRA instructions: lui, blt, andi
module TopLevelProcessor #(parameter PROGRAM = 1) (
    input         clk,
    input         rst,
    input  [15:0] sw,
    input  [15:0] btns,
    output [15:0] led
);
    // ---------------- wires ----------------
    wire [31:0] pc, pc_plus4, pc_next;
    wire [31:0] branch_target, pc_after_branch, jalr_target;
    wire [31:0] instruction, imm;
    wire [31:0] ReadData1, ReadData2;
    wire [31:0] alu_a, alu_b, ALUResult;
    wire [31:0] load_data, wb_data_1, write_back_data;
    wire [3:0]  ALUControl_sig;
    wire        Zero, Less, branch_taken, PCSrc;

    wire       RegWrite, ALUSrc, MemRead, MemWrite, Branch, Jal, Jalr, LuiSel;
    wire [1:0] MemtoReg, ALUOp;

    // instruction fields
    wire [6:0] opcode = instruction[6:0];
    wire [4:0] rd     = instruction[11:7];
    wire [2:0] funct3 = instruction[14:12];
    wire [4:0] rs1    = instruction[19:15];
    wire [4:0] rs2    = instruction[24:20];
    wire [6:0] funct7 = instruction[31:25];

    // ---------------- program counter path ----------------
    ProgramCounter pc_reg (.clk(clk), .reset(rst), .pc_next(pc_next), .pc(pc));
    pcAdder        pc_add (.pc(pc), .pc_plus4(pc_plus4));
    branchAdder    br_add (.pc(pc), .imm(imm), .branch_target(branch_target));

    assign PCSrc = branch_taken | Jal;

    mux2 pc_mux1 (.a(pc_plus4),        .b(branch_target), .sel(PCSrc), .y(pc_after_branch));
    assign jalr_target = {ALUResult[31:1], 1'b0};
    mux2 pc_mux2 (.a(pc_after_branch), .b(jalr_target),   .sel(Jalr),  .y(pc_next));

    // ---------------- fetch / decode ----------------
    instructionMemory #(.OPERAND_LENGTH(31), .PROGRAM(PROGRAM)) imem (
        .instAddress(pc), .instruction(instruction)
    );

    ControlUnit ctrl (
        .opcode(opcode), .RegWrite(RegWrite), .ALUSrc(ALUSrc), .MemRead(MemRead),
        .MemWrite(MemWrite), .MemtoReg(MemtoReg), .Branch(Branch), .Jal(Jal),
        .Jalr(Jalr), .LuiSel(LuiSel), .ALUOp(ALUOp)
    );

    immGen imm_gen (.inst(instruction), .imm(imm));

    RegisterFile regfile (
        .clk(clk), .rst(rst), .WriteEnable(RegWrite), .rs1(rs1), .rs2(rs2), .rd(rd),
        .WriteData(write_back_data), .ReadData1(ReadData1), .ReadData2(ReadData2)
    );

    // ---------------- execute ----------------
    // lui (EXTRA): ALU input A is forced to 0, so result = 0 + (imm20 << 12)
    mux2 alu_a_mux (.a(ReadData1), .b(32'd0), .sel(LuiSel), .y(alu_a));
    mux2 alu_b_mux (.a(ReadData2), .b(imm),   .sel(ALUSrc), .y(alu_b));

    ALUControl alu_control (.ALUOp(ALUOp), .funct3(funct3), .funct7(funct7), .ALUControl(ALUControl_sig));
    ALU        alu (.A(alu_a), .B(alu_b), .ALUControl(ALUControl_sig), .ALUResult(ALUResult), .Zero(Zero), .Less(Less));
    BranchUnit branch_unit (.Branch(Branch), .funct3(funct3), .Zero(Zero), .Less(Less), .branch_taken(branch_taken));

    // ---------------- memory system (data memory + memory-mapped LEDs / switches) ----------------
    addressDecoderTop memory_system (
        .clk(clk), .rst(rst), .address(ALUResult), .readEnable(MemRead), .writeEnable(MemWrite),
        .writeData(ReadData2), .switches_in(sw), .btns(btns),
        .readData(load_data), .leds_out(led)
    );

    // ---------------- write back ----------------
    mux2 wb_mux1 (.a(ALUResult), .b(load_data), .sel(MemtoReg[0]), .y(wb_data_1));
    mux2 wb_mux2 (.a(wb_data_1), .b(pc_plus4),  .sel(MemtoReg[1]), .y(write_back_data));
endmodule
