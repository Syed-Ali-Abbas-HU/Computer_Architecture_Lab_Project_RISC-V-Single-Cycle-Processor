// Decides whether a branch is taken, using funct3:
//   000 = beq, 001 = bne, 100 = blt
//
// EXTRA INSTRUCTION touching this module:
//   blt : the (funct3 == 100) & Less term
module BranchUnit (
    input        Branch,
    input  [2:0] funct3,
    input        Zero,
    input        Less,
    output       branch_taken
);
    assign branch_taken = Branch & (
                            ((funct3 == 3'b000) &  Zero) |   // beq
                            ((funct3 == 3'b001) & ~Zero) |   // bne
                            ((funct3 == 3'b100) &  Less));   // blt (EXTRA)
endmodule
