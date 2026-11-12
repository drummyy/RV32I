`timescale 1ns / 1ps


module mux4_tb();

logic [31:0] d0, d1, d2, d3, y1;
logic [1:0] sel;

mux4 dut (.a(d0), .b(d1), .c(d2), .d(d3), .out(y1), .sel(sel));

int errors = 0;

task automatic check( input [31:0] expected, input string msg);
  if(y1 !== expected) begin 
    $error("%s, expected: %h, recieved: %h", msg, expected, y1);
    errors++;
  end
endtask 

initial begin
 d0 = 32'hAF2CC213;
 d1 = 32'h3BA1FFFF;
 d2 = 32'hFFA23CBA;
 d3 = 32'h41ADFC2A;
 #10;
 sel = 2'd0;  #10;

 check(d0, "sel = 0");

 sel = 2'd1; #10;
 check(d1, "sel = 1");

 sel = 2'd2; #10;
 check(d2, "sel = 2");

 sel = 2'd3; #10;
 check(d3, "sel = 3");

 sel = 2'bxx; #10;
 check(32'bx, "sel = 2'bxx");
 
if(errors != 0) $display("FAIL");
else $display("PASS");

$finish;
end

endmodule
