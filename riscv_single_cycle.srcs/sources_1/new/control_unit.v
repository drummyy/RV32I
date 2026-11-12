module control_unit (
    input  [6:0] op,
    input  [2:0] funct3,
    input        funct7_5,
    input        zero,
    output       regWrite,
    output [1:0] immSrc,
    output       aluSrc,
    output       memWrite,
    output [1:0] resultSrc,
    output [3:0] aluControl,
    output       pcSrc
);

wire branch, jump;
wire [1:0] aluOp;

main_decoder md (.op(op), .regWrite(regWrite), .immSrc(immSrc), .aluSrc(aluSrc),
                 .memWrite(memWrite), .resultSrc(resultSrc), .branch(branch),
                 .jump(jump), .aluOp(aluOp));

alu_decoder  ad (.aluOp(aluOp), .funct3(funct3), .funct7_5(funct7_5),
                 .op5(op[5]), .aluControl(aluControl));

assign pcSrc = (branch & zero) | jump;

endmodule