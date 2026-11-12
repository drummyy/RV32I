`timescale 1ns / 1ps

module tb_pc_target_addr();

logic [31:0] pc, imm, target;

pc_target_addr dut (.PC(pc), .immExt(imm), .PCTarget(target));

int errors = 0;

task automatic check(input [31:0] actual, input [31:0] expected, input string msg);
  if(actual !== expected) begin 
    $error("%s, actual: %h, expected: %h", msg, actual, expected);
    errors++;
  end
endtask

typedef struct packed {
    logic [31:0] pc;
    logic [31:0] imm;
    logic [31:0] expected;
  } vec_t;

  vec_t vec [6];
  initial begin
  vec[0] = '{pc: 32'h10, imm: 32'hFFFFFFF8, expected: 32'h08};
  vec[1] = '{pc: 32'h0, imm: 32'h0, expected: 32'h0};
  vec[2] = '{pc: 32'h0, imm: 32'h08, expected: 32'h08};
  vec[3] = '{pc: 32'hFFFFFFFC, imm: 32'h04, expected: 32'h0};
  vec[4] = '{pc: 32'h00000004, imm: 32'hFFFFFFF8, expected: 32'hFFFFFFFC};
  vec[5] = '{pc: 32'h0100, imm: 32'hFFE, expected: 32'h10FE};

  foreach(vec[i]) begin
    pc = vec[i].pc;
    imm = vec[i].imm;
    #10;
    check(target, vec[i].expected, $sformatf("test case: %0d", i));
  end

  if(errors !== 0) $display("FAIL, number of errors: %0d", errors);
  else $display("PASS");

  $finish;
end

endmodule
