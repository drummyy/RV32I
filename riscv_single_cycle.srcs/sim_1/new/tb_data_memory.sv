`timescale 1ns / 1ps
`default_nettype none

module tb_data_memory();

logic        clk = 0;
logic [31:0] a, wd, rd;
logic        we;

always #5 clk = ~clk;   // 10 ns period

data_memory dut (.clk(clk), .A(a), .WD(wd), .WE(we), .RD(rd));

int errors = 0;

// ---------------------------------------------------------------
// Shadow model: 256 words, indexed from the byte address in a
// different way than the RTL (shift + mask, not a bit slice)
// ---------------------------------------------------------------
logic [31:0] shadow [256];

function automatic int word_idx(input logic [31:0] addr);
  return (addr >> 2) & 32'hFF;
endfunction

// ---------------------------------------------------------------
// Checker
// ---------------------------------------------------------------
task automatic check(input logic [31:0] actual, input logic [31:0] expected, input string msg);
  if (actual !== expected) begin
    $error("%s: actual %h, expected %h (A=%h)", msg, actual, expected, a);
    errors++;
  end
endtask

// ---------------------------------------------------------------
// Driver tasks
// ---------------------------------------------------------------
task automatic write_mem(input logic [31:0] addr, input logic [31:0] data);
  a  = addr;
  wd = data;
  we = 1;
  @(posedge clk);                 // the DUT writes on this edge
  shadow[word_idx(addr)] = data;  // shadow follows at the same edge
  #1;
  we = 0;                         // drop enable just after the edge
endtask

task automatic read_check(input logic [31:0] addr, input string msg);
  a = addr;
  #1;                             // read is combinational
  check(rd, shadow[word_idx(addr)], $sformatf("%s read @%h", msg, addr));
endtask

// ---------------------------------------------------------------
// Concurrent assertion: if no write happened on the last edge and
// the address hasn't changed, the read data must not change.
// (If xsim rejects this, delete it; the rest of the test still works.)
// ---------------------------------------------------------------
assert_no_spurious_change: assert property (
  @(posedge clk) (!$past(we) && $stable(a)) |-> $stable(rd))
  else $error("RD changed without a write or address change");

// ---------------------------------------------------------------
// Main test
// ---------------------------------------------------------------
initial begin
  // Initialize everything at time 0
  we = 0; a = 0; wd = 0;
  foreach (shadow[i]) shadow[i] = 32'b0;
  @(posedge clk); #1;

  // 1. Initial contents: all 256 words should read 0
  //    (this catches the i < 255 init-loop bug on word 255)
  for (int i = 0; i < 256; i++)
    read_check(i * 4, "init");

  // 2. Write then read back, including the first and last words
  write_mem(32'h000, 32'hAAAA_5555);
  write_mem(32'h004, 32'h1234_5678);
  write_mem(32'h008, 32'hDEAD_BEEF);
  write_mem(32'h3FC, 32'hCAFE_F00D);
  read_check(32'h000, "readback");
  read_check(32'h004, "readback");
  read_check(32'h008, "readback");
  read_check(32'h3FC, "readback");

  // 3. Untouched neighbors: word 3 was never written
  read_check(32'h00C, "neighbor");

  // 4. WE = 0 must not write
  a = 32'h004; wd = 32'hFFFF_FFFF; we = 0;
  @(posedge clk); #1;
  read_check(32'h004, "we=0");           // still 12345678

  // 5. Write lands on the edge, not before
  a = 32'h010; wd = 32'h0BAD_CAFE; we = 1;
  #1;
  check(rd, 32'h0, "before edge: old value still visible");
  @(posedge clk);
  shadow[word_idx(32'h010)] = 32'h0BAD_CAFE;
  #1; we = 0;
  check(rd, 32'h0BAD_CAFE, "after edge: new value visible");

  // 6. Aliasing: only A[9:2] is decoded, so 0x408 hits the same word as 0x008
  //    (literal expected value, independent of the shadow)
  a = 32'h408; #1;
  check(rd, 32'hDEAD_BEEF, "alias 0x408 -> 0x008");

  // 7. Random traffic: word-aligned addresses, half inside the
  //    1 KB range and half anywhere in 32 bits (to exercise aliasing)
  repeat (5000) begin
    logic [31:0] addr;
    addr = ($urandom_range(1, 0) == 0) ? ($urandom & 32'h0000_03FC)
                                       : ($urandom & 32'hFFFF_FFFC);
    write_mem(addr, $urandom);
    read_check(addr, "random same addr");
    read_check($urandom & 32'hFFFF_FFFC, "random other addr");
  end

  // 8. Summary
  if (errors != 0) $display("FAIL: %0d errors", errors);
  else             $display("PASS");
  $finish;
end

// Timeout safety net
initial begin
  #10_000_000;
  $error("TIMEOUT");
  $finish;
end

endmodule
`default_nettype wire