// program counter

module pc_register #(parameter WIDTH = 32)(

    input clk,
    input reset,
    input [WIDTH - 1:0] PCNext,
    output reg[WIDTH - 1:0] PC

);


always @(posedge clk) begin
    if(reset) PC <= 32'b0;
    else PC <= PCNext;

end

endmodule