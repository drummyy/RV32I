`timescale 1ns / 1ps

module tb_pc_register();

logic [31:0] pcnext, pc;
logic clk = 0; 
logic rst;

always #5 clk = ~clk; //10 ns period 

pc_register dut(.PCNext(pcnext), .PC(pc), .clk(clk), .reset(rst));

int errors = 0;

task automatic check(input [31:0] actual, input [31:0] expected, input string msg);
  if(actual !== expected) begin
    $error("%s, actual: %h, expected: %h", msg, actual, expected);
    errors++;
  end
endtask

initial begin
  rst = 0;
  pcnext = 32'hFAFAFAFA;

  @(posedge clk); #1;
  check(pc, pcnext, "reset = 0");

 rst = 1;
 @(posedge clk); #1;
 check(pc, 32'b0, "reset = 1");

 pcnext = 32'h1ABAFFFF;
 rst = 0;
 @(posedge clk); #1;
 check(pc, pcnext, "reset = 0");

 if(errors !== 0) $display("FAIL");
 else $display("PASS");

 $finish;
end

initial begin //timeout catch
  #1000;
  $error("timeout");
end

endmodule
