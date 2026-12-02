// ALU control (Lab 9): ALUOp + funct3 + funct7 -> 4-bit ALUControl.
//   0000 AND   0001 OR   0010 ADD   0011 XOR   0100 SLL   0101 SRL   0110 SUB
//
// EXTRA INSTRUCTION touching this module:
//   andi : the new ALUOp = 11 case (funct3 = 111 -> AND). addi (funct3 = 000) still gives ADD.
module ALUControl (
    input      [1:0] ALUOp,
    input      [2:0] funct3,
    input      [6:0] funct7,
    output reg [3:0] ALUControl
);
    always @(*) begin
        case (ALUOp)
            2'b00: ALUControl = 4'b0010;                       // add (lw, sw, jalr, lui)
            2'b01: ALUControl = 4'b0110;                       // subtract (branches)
            2'b10: begin                                       // R-type
                case (funct3)
                    3'b000:  ALUControl = (funct7[5]) ? 4'b0110 : 4'b0010;   // sub : add
                    3'b001:  ALUControl = 4'b0100;                           // sll
                    3'b100:  ALUControl = 4'b0011;                           // xor
                    3'b101:  ALUControl = 4'b0101;                           // srl
                    3'b110:  ALUControl = 4'b0001;                           // or
                    3'b111:  ALUControl = 4'b0000;                           // and
                    default: ALUControl = 4'b0010;
                endcase
            end
            2'b11: begin                                       // I-type ALU
                case (funct3)
                    3'b000:  ALUControl = 4'b0010;                           // addi
                    3'b111:  ALUControl = 4'b0000;                           // andi (EXTRA)
                    default: ALUControl = 4'b0010;
                endcase
            end
            default: ALUControl = 4'b0010;
        endcase
    end
endmodule
