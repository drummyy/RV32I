`timescale 1ns / 1ps
`default_nettype none

module tb_register_file();

logic [4:0] a1, a2, a3;
logic we3;
logic [31:0] rd1, rd2, wd3;
logic clk = 0;

always #5 clk = ~clk;

register_file dut(.A1(a1), .A2(a2), .A3(a3), .WE3(we3), .RD1(rd1), .RD2(rd2), .WD3(wd3), .clk(clk));

logic [31:0] shadow [32];

initial begin
  foreach(shadow[i]) begin
    shadow[i] = 32'b0;
  end
end

int errors = 0;

task automatic check(input logic [31:0] actual, input logic [31:0] expected, input string msg);
  if(actual !== expected) begin
  $error("%s, actual: %h, expected: %h", msg, actual, expected);
  errors++;
end
endtask


task automatic write_reg(input [4:0] addr, input [31:0] data);
  a3 = addr;
  wd3 = data;
  we3 = 1;
  @(posedge clk);
  if (addr !== 0) shadow[addr] = data;
  #1;
  we3 = 0;
endtask

task automatic read_check(input logic [4:0] addr1, input logic [4:0] addr2);
  a1 = addr1;
  a2 = addr2;
  #1;
  check(rd1, shadow[addr1], $sformatf("RD1 reading x%0d", addr1));
  check(rd2, shadow[addr2], $sformatf("RD2 reading x%0d", addr2));
endtask

assert_x0_rd1: assert property (@(posedge clk) (a1 == 5'd0) |-> (rd1 === 32'd0))
  else $error("RD1 returned nonzero for x0: %h", rd1);

assert_x0_rd2: assert property (@(posedge clk) (a2 == 5'd0) |-> (rd2 === 32'd0))
  else $error("RD2 returned nonzero for x0: %h", rd2);

initial begin
we3 = 0; a1 = 0; a2 = 0; a3 = 0; wd3 = 0;
write_reg(5, 32'hAAAA5555);
read_check(5, 0);                   // x5 should hold the value, x0 should be 0

write_reg(0, 32'hDEADBEEF);         // must be ignored
read_check(0, 0);

we3 = 0; a3 = 7; wd3 = 32'h1234;    // we3 = 0: attempted write must not land
@(posedge clk); #1;
read_check(7, 7);                   // shadow[7] wasn't updated, so this expects the old value

repeat (5000) begin
  write_reg($urandom_range(31, 0), $urandom);
  read_check($urandom_range(31, 0), $urandom_range(31, 0));
end

if(errors !== 0) $display("FAIl");
else $display("PASS");

$finish;
end

initial begin
  repeat(5000) #1000;
  $error("TIMEOUT");
  $finish;
end

endmodule
`default_nettype wire
