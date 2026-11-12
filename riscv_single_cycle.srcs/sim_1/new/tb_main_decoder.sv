`timescale 1ns / 1ps
`default_nettype none

module tb_main_decoder();

logic [6:0] op;
logic       regWrite, aluSrc, memWrite, branch, jump;
logic [1:0] immSrc, resultSrc, aluOp;

main_decoder dut (.op(op), .regWrite(regWrite), .immSrc(immSrc), .aluSrc(aluSrc),
                  .memWrite(memWrite), .resultSrc(resultSrc), .branch(branch),
                  .jump(jump), .aluOp(aluOp));

int errors = 0;

task automatic check(input logic [31:0] actual, input logic [31:0] expected, input string msg);
  if (actual !== expected) begin
    $error("%s: actual %h, expected %h (op=%b)", msg, actual, expected, op);
    errors++;
  end
endtask

// One row per supported instruction. Each field is its own column,
// worked out from the datapath, not packed like the RTL's bus.
typedef struct {
  logic [6:0] op;
  logic       regWrite;
  logic [1:0] immSrc;
  logic       aluSrc;
  logic       memWrite;
  logic [1:0] resultSrc;
  logic       branch;
  logic       jump;
  logic [1:0] aluOp;
  string      name;
} row_t;

row_t rows [6];

function automatic bit is_supported(input logic [6:0] o);
  foreach (rows[i]) if (rows[i].op == o) return 1;
  return 0;
endfunction

initial begin
  //              op         RW IS    AS MW RS    Br J  AOp    name
  rows[0] = '{7'b0000011, 1, 2'b00, 1, 0, 2'b01, 0, 0, 2'b00, "lw"};
  rows[1] = '{7'b0100011, 0, 2'b01, 1, 1, 2'b00, 0, 0, 2'b00, "sw"};
  rows[2] = '{7'b0110011, 1, 2'b00, 0, 0, 2'b00, 0, 0, 2'b10, "R-type"};
  rows[3] = '{7'b1100011, 0, 2'b10, 0, 0, 2'b00, 1, 0, 2'b01, "beq"};
  rows[4] = '{7'b0010011, 1, 2'b00, 1, 0, 2'b00, 0, 0, 2'b10, "I-type ALU"};
  rows[5] = '{7'b1101111, 1, 2'b11, 0, 0, 2'b10, 0, 1, 2'b00, "jal"};

  // 1. Supported opcodes: every output against the table
  foreach (rows[i]) begin
    op = rows[i].op;
    #1;
    check(regWrite,  rows[i].regWrite,  {rows[i].name, " regWrite"});
    check(immSrc,    rows[i].immSrc,    {rows[i].name, " immSrc"});
    check(aluSrc,    rows[i].aluSrc,    {rows[i].name, " aluSrc"});
    check(memWrite,  rows[i].memWrite,  {rows[i].name, " memWrite"});
    check(resultSrc, rows[i].resultSrc, {rows[i].name, " resultSrc"});
    check(branch,    rows[i].branch,    {rows[i].name, " branch"});
    check(jump,      rows[i].jump,      {rows[i].name, " jump"});
    check(aluOp,     rows[i].aluOp,     {rows[i].name, " aluOp"});
  end

  // 2. Exhaustive sweep over all 128 opcodes
  for (int i = 0; i < 128; i++) begin
    op = i[6:0];
    #1;
    // Safety properties that must hold for EVERY opcode
    if (^{regWrite, immSrc, aluSrc, memWrite, resultSrc, branch, jump, aluOp} === 1'bx) begin
      $error("X on an output (op=%b)", op);
      errors++;
    end
    if (memWrite && regWrite) begin
      $error("regWrite and memWrite both set (op=%b)", op);
      errors++;
    end
    if (branch && jump) begin
      $error("branch and jump both set (op=%b)", op);
      errors++;
    end
    // Unsupported opcodes must do nothing
    if (!is_supported(op)) begin
      check({regWrite, memWrite, branch, jump}, 4'b0, "unsupported op must be inert");
    end
  end

  if (errors != 0) $display("FAIL: %0d errors", errors);
  else             $display("PASS");
  $finish;
end

endmodule
`default_nettype wire