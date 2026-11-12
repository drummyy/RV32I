// adds 4 to pc count

module pc_plus_4_addr #(parameter WIDTH = 32)(

  input [WIDTH - 1 : 0] PC,
  output [WIDTH - 1 : 0] PCNext

);

assign PCNext = PC + 32'd4;

endmodule
