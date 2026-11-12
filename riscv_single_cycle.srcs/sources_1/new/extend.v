module extend #(parameter WIDTH = 32)(

  input [WIDTH - 1 : 0] instruction,
  input [1:0] immSrc,
  output reg [WIDTH - 1 : 0] immExt

);

always @(*) begin 
  case (immSrc)

    // I type
    2'b00 : immExt = {{20{instruction[31]}}, instruction[31:20]};

    // S type
    2'b01 : immExt = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};

    // B type
    2'b10: immExt = {{19{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8], 1'b0};

    // J type
    2'b11: immExt = {{11{instruction[31]}}, instruction[31], instruction[19:12], instruction[20], instruction[30:21], 1'b0};

    default: immExt = 32'bx;

  endcase

end 
endmodule
