// Computes PC + (imm << 1). immGen gives B-type and J-type immediates without the
// always-zero bit 0, so we shift left by 1 here (same as the Lab 11 datapath).
module branchAdder (
    input  [31:0] pc,
    input  [31:0] imm,
    output [31:0] branch_target
);
    assign branch_target = pc + (imm << 1);
endmodule
