`timescale 1ns / 1ps
`default_nettype none

module tb_instruction_mem();

logic [31:0] a, rd;

instruction_mem dut (.A(a), .RD(rd));

int errors = 0;

localparam logic [31:0] NOP = 32'h00000013;

task automatic check(input logic [31:0] actual, input logic [31:0] expected, input string msg);
  if (actual !== expected) begin
    $error("%s: actual %h, expected %h (A=%h)", msg, actual, expected, a);
    errors++;
  end
endtask

task automatic fetch_check(input logic [31:0] addr, input logic [31:0] expected, input string msg);
  a = addr;
  #1;
  check(rd, expected, msg);
endtask

// Independent reference: filled differently from the DUT
// (same file, but indexed by a plain loop counter, not by A[9:2])
logic [31:0] ref_mem [0:255];

initial begin
  a = 0;
  for (int i = 0; i < 256; i++) ref_mem[i] = NOP;
  $readmemh("program.hex", ref_mem);

  #1;

  // 1. Known-answer checks (hardcoded, independent of any file or index logic)
  fetch_check(32'h00, 32'h00a00293, "KAT addi x5,x0,10");
  fetch_check(32'h04, 32'h01400313, "KAT addi x6,x0,20");
  fetch_check(32'h08, 32'h006283b3, "KAT add x7,x5,x6");

  // 2. Unused locations must be NOPs, not X
  fetch_check(32'h0C,  NOP, "first unused word");
  fetch_check(32'h3FC, NOP, "last word (index 255)");

  // 3. Full sweep: every word matches the reference array
  for (int i = 0; i < 256; i++)
    fetch_check(i * 4, ref_mem[i], $sformatf("sweep word %0d", i));

  // 4. Aliasing: only A[9:2] is decoded, so 0x400 wraps to word 0
  fetch_check(32'h400, 32'h00a00293, "alias 0x400 -> 0x000");
  fetch_check(32'h408, 32'h006283b3, "alias 0x408 -> 0x008");

  // 5. Low two address bits are ignored (documents current behavior)
  fetch_check(32'h01, 32'h00a00293, "A[1:0]=01 ignored");
  fetch_check(32'h07, 32'h01400313, "A[1:0]=11 ignored");

  // 6. Random addresses: compare against the reference, using shift+mask indexing
  repeat (2000) begin
    logic [31:0] addr;
    addr = $urandom;
    fetch_check(addr, ref_mem[(addr >> 2) & 32'hFF], $sformatf("random addr %h", addr));
  end

  if (errors != 0) $display("FAIL: %0d errors", errors);
  else             $display("PASS");
  $finish;
end

initial begin
  #1_000_000;
  $error("TIMEOUT");
  $finish;
end

endmodule
`default_nettype wire