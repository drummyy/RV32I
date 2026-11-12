// ImmSrc:    00 I, 01 S, 10 B, 11 J
// ResultSrc: 00 ALU result, 01 memory read data, 10 PC+4
// ALUOp:     00 add, 01 subtract, 10 decode funct3/funct7
module main_decoder (
    input  [6:0] op,
    output       regWrite,
    output [1:0] immSrc,
    output       aluSrc,
    output       memWrite,
    output [1:0] resultSrc,
    output       branch,
    output       jump,
    output [1:0] aluOp
);

reg [10:0] controls;
assign {regWrite, immSrc, aluSrc, memWrite, resultSrc, branch, jump, aluOp} = controls;

always @(*) begin
    case (op)
        //                 RW IS  AS MW RS  Br J  AOp
        7'b0000011: controls = 11'b1_00_1_0_01_0_0_00; // lw
        7'b0100011: controls = 11'b0_01_1_1_00_0_0_00; // sw
        7'b0110011: controls = 11'b1_00_0_0_00_0_0_10; // R-type
        7'b1100011: controls = 11'b0_10_0_0_00_1_0_01; // beq
        7'b0010011: controls = 11'b1_00_1_0_00_0_0_10; // I-type ALU (addi, ...)
        7'b1101111: controls = 11'b1_11_0_0_10_0_1_00; // jal
        default:    controls = 11'b0;
    endcase
end

endmodule