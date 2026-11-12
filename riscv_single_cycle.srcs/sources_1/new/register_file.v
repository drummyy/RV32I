module register_file #(parameter WIDTH = 32)(

    input clk,
    input [4:0] A1, //register to read
    input [4:0] A2, // register to read
    input [4:0] A3, //register to write 
    input wire WE3, // write enable bit
    input [WIDTH - 1:0] WD3, // data to write 
    output wire [WIDTH - 1:0] RD1, // data of register at address A1
    output wire [WIDTH - 1:0] RD2 // data of register at address A2
    
);

reg [WIDTH - 1:0] Register [WIDTH - 1:0];
integer i;

initial begin

    for(i = 0; i < 32; i = i + 1) // initialize all registers to value 0
        Register[i] = 32'b0;
        
end

always @(posedge clk) begin

    if(WE3 && (A3 != 5'd0)) // if write is enabled and x0 is not being written to
        Register[A3] <= WD3;

end

// read data from both address A1 and A2
assign RD1 = (A1 != 0) ? Register[A1] : 0;
assign RD2 = (A2 != 0) ? Register [A2] : 0;

endmodule
