`timescale 1ns / 1ps

module tb_alu();

logic [31:0] a, b, result;
logic [3:0] control;
logic zero;

alu dut(.srcA(a), .srcB(b), .aluResult(result), .aluControl(control), .zero(zero));

int errors = 0;

function automatic logic [31:0] model(input logic [31:0] d0, input logic [31:0] d1, input logic [3:0] op);
  int signed sa = d0;
  int unsigned ua = d0;
  int signed sb = d1;
  int unsigned ub = d1;
  int unsigned n = d1[4:0];

  case(op)
    4'b0000: return ua + ub;
    4'b0001: return ua - ub;
    4'b0010: return ua & ub;
    4'b0011: return ua | ub;
    4'b0100: return ua ^ ub;
    4'b0101: return ua << n;
    4'b0110: return ua >> n;
    4'b0111: return sa >>> n;
    4'b1000: return (ua < ub) ? 1 : 0;
    4'b1001: return (sa < sb) ? 1 : 0;
    default: return 32'b0;
  endcase

endfunction

task automatic check(input [31:0] a, input [31:0] b, input [3:0] op); begin
  if(model(a, b, op) !== result) begin
    $error("op: %b, a: %0d, b: %0d, result: %0d, expected: %0d", op, a, b, model(a,b,op), result);
    errors++;
  end  
  end
endtask

initial begin
  repeat (1000) begin
    a = $urandom;
    b = $urandom;
    control = $urandom_range(4'b1001, 4'b0000);
    #10;
    check(a, b, control);
  end
    if(errors !== 0) $display("FAIL");
    else $display("PASS");
    $finish;
end

  initial begin
    repeat(1000) #10000000;
    $error("Timeout");
  end
  
endmodule
