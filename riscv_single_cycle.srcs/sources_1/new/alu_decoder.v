// ALUControl: 0000 add, 0001 sub, 0010 and, 0011 or, 0100 xor,
//             0101 sll, 0110 srl, 0111 sra, 1000 sltu, 1001 slt
module alu_decoder (
    input  [1:0] aluOp,
    input  [2:0] funct3,
    input        funct7_5,   // instr[30]
    input        op5,        // op[5]: 1 = R-type, 0 = I-type ALU
    output reg [3:0] aluControl
);

always @(*) begin
    case (aluOp)
        2'b00: aluControl = 4'b0000;   // add (lw/sw/jal)
        2'b01: aluControl = 4'b0001;   // sub (beq)
        2'b10: begin
            case (funct3)
                3'b000:  aluControl = (op5 & funct7_5) ? 4'b0001 : 4'b0000; // sub / add / addi
                3'b001:  aluControl = 4'b0101;                              // sll, slli
                3'b010:  aluControl = 4'b1001;                              // slt, slti
                3'b011:  aluControl = 4'b1000;                              // sltu, sltiu
                3'b100:  aluControl = 4'b0100;                              // xor, xori
                3'b101:  aluControl = funct7_5 ? 4'b0111 : 4'b0110;         // sra/srai or srl/srli
                3'b110:  aluControl = 4'b0011;                              // or, ori
                3'b111:  aluControl = 4'b0010;                              // and, andi
                default: aluControl = 4'b0000;
            endcase
        end
        default: aluControl = 4'b0000;
    endcase
end

endmodule