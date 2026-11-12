`timescale 1ns / 1ps
// data memory used for anything larger than what will fit in register, all
// arithmetic is done on register

module data_memory #(parameter WIDTH = 32)(
    
    input clk,
    input [WIDTH - 1 : 0] A,
    input [WIDTH - 1 : 0] WD,
    input  WE,
    output wire [WIDTH - 1 : 0] RD

    );

  reg [WIDTH - 1 : 0] mem [0:255]; 
  integer i;

  initial begin 
    for (i = 0; i < 256; i = i + 1) begin // sets all values of mem initially to 0
      mem[i] = 32'b0;
    end
  end 

  assign RD = mem[A[9:2]];

  always @(posedge clk) begin 
    if(WE == 1'b1) begin 
     mem[A[9:2]] <= WD; // A[9:2] because there are 256 entries, storing as 256/4 aka >>2, only need 2^8 index bits therefore [9:2]
    end 
  end

  
endmodule
