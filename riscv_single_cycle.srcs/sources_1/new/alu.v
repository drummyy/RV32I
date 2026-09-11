// ALU

module alu #(parameter WIDTH = 32)(
    input [WIDTH-1:0] srcA,
    input [WIDTH-1:0] srcB,
    input [3:0] aluControl, // 4-bit input for extended controls
    output reg [WIDTH-1:0] aluResult,
    output wire zero
);

always @(*) begin
    case (aluControl) 
        4'b0000 : aluResult = srcA + srcB; // Addition
        4'b0001 : aluResult = srcA - srcB; // Subtraction
        4'b0010 : aluResult = srcA & srcB; // Bitwise AND
        4'b0011 : aluResult = srcA | srcB; // Bitwise OR
        4'b0100 : aluResult = srcA ^ srcB; // XOR
        4'b0101 : aluResult = srcA << srcB[4:0]; // Logical Shift Left
        4'b0110 : aluResult = srcA >> srcB[4:0]; // Logical Shift Right
        4'b0111 : aluResult = $signed(srcA) >>> srcB[4:0]; // Arithmetic Shift Right
        4'b1000 : aluResult = (srcA < srcB) ? 32'd1 : 32'd0; // SLTU
        4'b1001 : aluResult = ($signed(srcA) < $signed(srcB)) ? 1 : 0; // SLT
        default : aluResult = 0; // Default returns result as 0
    endcase

end

assign zero = (aluResult == 32'd0);

endmodule