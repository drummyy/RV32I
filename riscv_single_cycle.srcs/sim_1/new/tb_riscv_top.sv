`timescale 1ns / 1ps
`default_nettype none

`define REGS dut.reg_file.Register
`define DMEM dut.data_mem.mem

module tb_riscv_top();

logic       clk = 0;
logic       reset;
logic [3:0] led;

always #5 clk = ~clk;

riscv_top dut (.clk(clk), .reset(reset), .led(led));

int errors = 0;

task automatic check(input logic [31:0] actual, input logic [31:0] exp, input string msg);
  if (actual !== exp) begin
    $error("%s: actual %h, expected %h", msg, actual, exp);
    errors++;
  end
endtask

task automatic check_reg(input int n, input logic [31:0] exp, input string msg);
  check(`REGS[n], exp, $sformatf("x%0d (%s)", n, msg));
endtask

initial begin
  // Reset for two clock edges, then release just after an edge
  reset = 1;
  @(posedge clk); @(posedge clk); #1;
  check(dut.pc, 32'h0, "PC after reset");
  check(led, 4'h0, "led cleared by reset");
  reset = 0;

  // ~14 instructions execute before the halt loop; 40 cycles is plenty
  repeat (40) @(posedge clk);
  #1;

  // ---- Original program checks ----
  check_reg(0,  32'h0,         "x0 must stay 0");
  check_reg(1,  32'h0000_0020, "jal return address");
  check_reg(5,  32'd10,        "addi");
  check_reg(6,  32'd20,        "addi");
  check_reg(7,  32'd30,        "add");
  check_reg(8,  32'd30,        "lw after sw");
  check_reg(9,  32'd0,         "skipped by taken beq");
  check_reg(10, 32'd0,         "skipped by jal");
  check_reg(11, 32'd5,         "executed after jal target");

  // ---- LED program checks ----
  check_reg(12, 32'hF000_0000, "addi + slli built the LED address");
  check_reg(13, 32'd10,        "LED pattern");
  check(led, 4'hA,             "led register after sw");
  check_reg(14, 32'hA,         "lw read-back from LED register");

  // ---- Aliasing check ----
  // mem[0] still holds 30 from the first sw. If dmemWE ignored isLed,
  // the LED store would alias onto word 0 and overwrite it with 10.
  check(`DMEM[0], 32'd30, "LED store must not alias into data memory");

  check(dut.pc, 32'h3C, "PC parked on the halt loop");

  if (errors != 0) $display("FAIL: %0d errors", errors);
  else             $display("PASS");
  $finish;
end

initial begin
  #100_000;
  $error("TIMEOUT");
  $finish;
end

endmodule
`default_nettype wire