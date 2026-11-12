`timescale 1ns / 1ps
// given instruction gives address to register file

module instruction_mem #(parameter WIDTH = 32)(

input [WIDTH - 1 : 0] A,
output [WIDTH - 1 : 0] RD

);

integer i;
reg [WIDTH - 1 : 0] mem [0:255];

initial begin 
  for(i = 0; i < 256; i = i + 1)
      mem[i] = 32'h00000013;
  $readmemh("/home/benjamin/projects/personal/RV32I/program.hex", mem);
end 

assign RD = mem[A[9:2]]; //byte addressed, so divide by 4 aka >> 2

endmodule
