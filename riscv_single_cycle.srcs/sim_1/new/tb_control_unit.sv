`timescale 1ns / 1ps
`default_nettype none

module tb_control_unit();

logic [6:0] op;
logic [2:0] funct3;
logic       funct7_5, zero;
logic       regWrite, aluSrc, memWrite, pcSrc;
logic [1:0] immSrc, resultSrc;
logic [3:0] aluControl;

control_unit dut (.op(op), .funct3(funct3), .funct7_5(funct7_5), .zero(zero),
                  .regWrite(regWrite), .immSrc(immSrc), .aluSrc(aluSrc),
                  .memWrite(memWrite), .resultSrc(resultSrc),
                  .aluControl(aluControl), .pcSrc(pcSrc));

int errors = 0;

task automatic check(input logic actual, input logic exp, input string msg);
  if (actual !== exp) begin
    $error("%s: actual %b, expected %b (op=%b zero=%b)", msg, actual, exp, op, zero);
    errors++;
  end
endtask

initial begin
  funct3 = 0; funct7_5 = 0;

  // Directed: beq taken / not taken, jal, and a non-branch with zero=1
  op = 7'b1100011; zero = 0; #1; check(pcSrc, 0, "beq, zero=0: not taken");
  op = 7'b1100011; zero = 1; #1; check(pcSrc, 1, "beq, zero=1: taken");
  op = 7'b1101111; zero = 0; #1; check(pcSrc, 1, "jal always jumps");
  op = 7'b0110011; zero = 1; #1; check(pcSrc, 0, "R-type must ignore zero");
  op = 7'b0000011; zero = 1; #1; check(pcSrc, 0, "lw must ignore zero");

  // Exhaustive: all opcodes x zero in {0,1}. Expected pcSrc written from the spec.
  for (int i = 0; i < 128; i++) begin
    for (int z = 0; z < 2; z++) begin
      op = i[6:0]; zero = z[0];
      #1;
      check(pcSrc, ((op == 7'b1100011) && zero) || (op == 7'b1101111),
            $sformatf("sweep op=%b zero=%0d", op, z));
      if (^{regWrite, immSrc, aluSrc, memWrite, resultSrc, aluControl, pcSrc} === 1'bx) begin
        $error("X on an output (op=%b)", op);
        errors++;
      end
    end
  end

  if (errors != 0) $display("FAIL: %0d errors", errors);
  else             $display("PASS");
  $finish;
end

endmodule
`default_nettype wire