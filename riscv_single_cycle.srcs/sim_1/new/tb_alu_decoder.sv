`timescale 1ns / 1ps
`default_nettype none

module tb_alu_decoder();

logic [1:0] aluOp;
logic [2:0] funct3;
logic       funct7_5, op5;
logic [3:0] aluControl;

alu_decoder dut (.aluOp(aluOp), .funct3(funct3), .funct7_5(funct7_5),
                 .op5(op5), .aluControl(aluControl));

int errors = 0;

// ALU codes, named so the expected-value function reads like the spec
localparam logic [3:0] ADD = 4'b0000, SUB = 4'b0001, AND_ = 4'b0010, OR_ = 4'b0011,
                       XOR_ = 4'b0100, SLL = 4'b0101, SRL = 4'b0110, SRA = 4'b0111,
                       SLTU = 4'b1000, SLT = 4'b1001;

// Expected value written as if/else on instruction meaning,
// not as a copy of the RTL's nested case
function automatic logic [3:0] expected(input logic [1:0] aop, input logic [2:0] f3,
                                        input logic f7, input logic o5);
  if (aop == 2'b00) return ADD;                 // lw/sw address calc
  if (aop == 2'b01) return SUB;                 // beq compare
  if (aop == 2'b10) begin
    if (f3 == 3'b000 && o5 && f7) return SUB;   // sub (R-type only)
    if (f3 == 3'b000)             return ADD;   // add, addi
    if (f3 == 3'b001)             return SLL;
    if (f3 == 3'b010)             return SLT;
    if (f3 == 3'b011)             return SLTU;
    if (f3 == 3'b100)             return XOR_;
    if (f3 == 3'b101 && f7)       return SRA;
    if (f3 == 3'b101)             return SRL;
    if (f3 == 3'b110)             return OR_;
    return AND_;                                // f3 == 111
  end
  return ADD;                                   // aluOp == 11: unused, defaults to add
endfunction

task automatic check(input logic [3:0] actual, input logic [3:0] exp, input string msg);
  if (actual !== exp) begin
    $error("%s: actual %b, expected %b (aluOp=%b f3=%b f7_5=%b op5=%b)",
           msg, actual, exp, aluOp, funct3, funct7_5, op5);
    errors++;
  end
endtask

initial begin
  // 1. Hand-picked cases, including the addi trap
  aluOp = 2'b10; funct3 = 3'b000; funct7_5 = 1'b0; op5 = 1'b1; #1; check(aluControl, 4'b0000, "add");
  aluOp = 2'b10; funct3 = 3'b000; funct7_5 = 1'b1; op5 = 1'b1; #1; check(aluControl, 4'b0001, "sub");
  aluOp = 2'b10; funct3 = 3'b000; funct7_5 = 1'b1; op5 = 1'b0; #1; check(aluControl, 4'b0000, "addi with imm bit 30 set must still ADD");
  aluOp = 2'b10; funct3 = 3'b101; funct7_5 = 1'b0; op5 = 1'b1; #1; check(aluControl, 4'b0110, "srl");
  aluOp = 2'b10; funct3 = 3'b101; funct7_5 = 1'b1; op5 = 1'b1; #1; check(aluControl, 4'b0111, "sra");
  aluOp = 2'b10; funct3 = 3'b101; funct7_5 = 1'b1; op5 = 1'b0; #1; check(aluControl, 4'b0111, "srai");
  aluOp = 2'b10; funct3 = 3'b010; funct7_5 = 1'b0; op5 = 1'b1; #1; check(aluControl, 4'b1001, "slt");
  aluOp = 2'b10; funct3 = 3'b011; funct7_5 = 1'b0; op5 = 1'b1; #1; check(aluControl, 4'b1000, "sltu");
  aluOp = 2'b00; funct3 = 3'b111; funct7_5 = 1'b1; op5 = 1'b1; #1; check(aluControl, 4'b0000, "aluOp 00 ignores funct");
  aluOp = 2'b01; funct3 = 3'b111; funct7_5 = 1'b1; op5 = 1'b1; #1; check(aluControl, 4'b0001, "aluOp 01 ignores funct");

  // 2. Exhaustive: all 4 x 8 x 2 x 2 = 128 input combinations
  for (int i = 0; i < 128; i++) begin
    {aluOp, funct3, funct7_5, op5} = i[6:0];
    #1;
    check(aluControl, expected(aluOp, funct3, funct7_5, op5), $sformatf("sweep %0d", i));
  end

  if (errors != 0) $display("FAIL: %0d errors", errors);
  else             $display("PASS");
  $finish;
end

endmodule
`default_nettype wire