// 32-bit ALU (Lab 6): ADD, SUB, SLL, SRL, AND, OR, XOR.
// Zero = (ALUResult == 0).
//
// EXTRA INSTRUCTION touching this module:
//   blt : the new Less output = signed (A < B)
module ALU (
    input      [31:0] A,
    input      [31:0] B,
    input      [3:0]  ALUControl,
    output reg [31:0] ALUResult,
    output            Zero,
    output            Less
);
    always @(*) begin
        case (ALUControl)
            4'b0000: ALUResult = A & B;
            4'b0001: ALUResult = A | B;
            4'b0010: ALUResult = A + B;
            4'b0011: ALUResult = A ^ B;
            4'b0100: ALUResult = A << B[4:0];
            4'b0101: ALUResult = A >> B[4:0];
            4'b0110: ALUResult = A - B;
            default: ALUResult = 32'd0;
        endcase
    end

    assign Zero = (ALUResult == 32'd0);
    assign Less = ($signed(A) < $signed(B));      // EXTRA (blt)
endmodule
