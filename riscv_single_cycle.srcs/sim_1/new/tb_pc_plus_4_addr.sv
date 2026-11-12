
`timescale 1ns / 1ps

module tb_pc_plus_4_addr();

logic [31:0] pc, pcnext;

pc_plus_4_addr dut (.PC(pc), .PCNext(pcnext));

int errors = 0;

task automatic check(input [31:0] actual, input [31:0] expected, input string msg);
  if(actual !== expected) begin 
    $error("%s, actual: %h, expected: %h", msg, actual, expected);
    errors++;
  end
endtask

typedef struct packed {
    logic [31:0] pc;
    logic [31:0] expected;
  } vec_t;

  vec_t vec [6];
  initial begin
  vec[0] = '{pc: 32'h10, expected: 32'h14};
  vec[1] = '{pc: 32'h0, expected: 32'h4};
  vec[2] = '{pc: 32'h0, expected: 32'h04};
  vec[3] = '{pc: 32'hFFFFFFFC, expected: 32'h0};
  vec[4] = '{pc: 32'h00000004, expected: 32'h08};
  vec[5] = '{pc: 32'h0100, expected: 32'h104};

  foreach(vec[i]) begin
    pc = vec[i].pc;
    #10;
    check(pcnext, vec[i].expected, $sformatf("test case: %0d", i));
  end

  if(errors !== 0) $display("FAIL, number of errors: %0d", errors);
  else $display("PASS");

  $finish;
end
endmodule
