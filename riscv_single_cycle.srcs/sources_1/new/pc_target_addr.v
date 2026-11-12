`timescale 1ns / 1ps

module pc_target_addr #(parameter WIDTH = 32)(
  
  input [WIDTH - 1 : 0] PC,
  input [WIDTH - 1 : 0] immExt,
  output [WIDTH - 1 : 0] PCTarget 

    );

assign PCTarget = PC + immExt;

endmodule
