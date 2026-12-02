// Immediate generator.
//   I-type : addi, andi, lw, jalr
//   S-type : sw
//   B-type : beq, bne, blt   (output is imm[12:1], sign-extended; branchAdder shifts it left by 1)
//   J-type : jal             (output is imm[20:1], sign-extended; branchAdder shifts it left by 1)
//   U-type : lui             <-- EXTRA INSTRUCTION 1 (lui)
module immGen (
    input      [31:0] inst,
    output reg [31:0] imm
);
    wire [6:0] opcode = inst[6:0];

    always @(*) begin
        case (opcode)
            7'b0000011: imm = {{20{inst[31]}}, inst[31:20]};                                   // lw
            7'b0010011: imm = {{20{inst[31]}}, inst[31:20]};                                   // addi, andi
            7'b1100111: imm = {{20{inst[31]}}, inst[31:20]};                                   // jalr
            7'b0100011: imm = {{20{inst[31]}}, inst[31:25], inst[11:7]};                       // sw
            7'b1100011: imm = {{21{inst[31]}}, inst[7], inst[30:25], inst[11:8]};              // beq, bne, blt
            7'b1101111: imm = {{13{inst[31]}}, inst[19:12], inst[20], inst[30:21]};            // jal
            7'b0110111: imm = {inst[31:12], 12'b0};                                            // lui (EXTRA)
            default:    imm = 32'd0;
        endcase
    end
endmodule
