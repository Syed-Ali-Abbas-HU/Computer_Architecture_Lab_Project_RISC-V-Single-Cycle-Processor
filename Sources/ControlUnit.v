// Main control unit (Lab 9): decodes the opcode into control signals.
//   MemtoReg: 00 = ALU result, 01 = memory / I/O read data, 10 = PC + 4 (jal, jalr)
//   ALUOp   : 00 = add, 01 = subtract (branches), 10 = R-type (use funct3/funct7),
//             11 = I-type ALU (use funct3: addi = add, andi = and)
//
// EXTRA INSTRUCTIONS touching this module:
//   lui  : opcode 0110111 row (new LuiSel signal)
//   andi : opcode 0010011 row now outputs ALUOp = 11 so ALUControl can look at funct3
//   blt  : needs no change here (it shares the branch row; BranchUnit uses funct3)
module ControlUnit (
    input      [6:0] opcode,
    output reg       RegWrite,
    output reg       ALUSrc,
    output reg       MemRead,
    output reg       MemWrite,
    output reg [1:0] MemtoReg,
    output reg       Branch,
    output reg       Jal,
    output reg       Jalr,
    output reg       LuiSel,
    output reg [1:0] ALUOp
);
    always @(*) begin
        // default values: do nothing
        RegWrite = 0; ALUSrc = 0; MemRead = 0; MemWrite = 0; MemtoReg = 2'b00;
        Branch = 0; Jal = 0; Jalr = 0; LuiSel = 0; ALUOp = 2'b00;

        case (opcode)
            7'b0110011: begin // R-type: add, sub, sll, srl, and, or, xor
                RegWrite = 1; ALUOp = 2'b10;
            end
            7'b0010011: begin // addi (base) and andi (EXTRA)
                RegWrite = 1; ALUSrc = 1; ALUOp = 2'b11;
            end
            7'b0000011: begin // lw
                RegWrite = 1; ALUSrc = 1; MemRead = 1; MemtoReg = 2'b01; ALUOp = 2'b00;
            end
            7'b0100011: begin // sw
                ALUSrc = 1; MemWrite = 1; ALUOp = 2'b00;
            end
            7'b1100011: begin // beq, bne, blt
                Branch = 1; ALUOp = 2'b01;
            end
            7'b1101111: begin // jal
                RegWrite = 1; Jal = 1; MemtoReg = 2'b10;
            end
            7'b1100111: begin // jalr
                RegWrite = 1; ALUSrc = 1; Jalr = 1; MemtoReg = 2'b10; ALUOp = 2'b00;
            end
            7'b0110111: begin // lui (EXTRA)
                RegWrite = 1; ALUSrc = 1; LuiSel = 1; ALUOp = 2'b00;
            end
            default: begin
            end
        endcase
    end
endmodule
