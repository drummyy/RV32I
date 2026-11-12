`timescale 1ns / 1ps

module tb_extend();

logic [31:0] instr, immExt;
logic [1:0]  immSrc;

extend dut (.instruction(instr), .immSrc(immSrc), .immExt(immExt));

int errors = 0;

task automatic check(input logic [31:0] actual, input logic [31:0] expected, input string msg);
  if (actual !== expected) begin
    $error("%s: actual %h, expected %h (instr=%h immSrc=%b)", msg, actual, expected, instr, immSrc);
    errors++;
  end
endtask

function automatic logic [31:0] encode(input int imm, input logic [1:0] fmt);
  logic [31:0] w, v;
  w = 32'h0;
  v = imm;                      // two's complement bit pattern
  case (fmt)
    2'b00: w[31:20] = v[11:0];                          // I
    2'b01: begin w[31:25] = v[11:5]; w[11:7] = v[4:0]; end   // S
    2'b10: begin                                        // B
      w[31]    = v[12];
      w[7]     = v[11];
      w[30:25] = v[10:5];
      w[11:8]  = v[4:1];
    end
    2'b11: begin                                        // J
      w[31]    = v[20];
      w[19:12] = v[19:12];
      w[20]    = v[11];
      w[30:21] = v[10:1];
    end
  endcase
  return w;
endfunction

function automatic logic [31:0] imm_mask(input logic [1:0] fmt);
  case (fmt)
    2'b00:   return 32'hFFF0_0000;   // I
    2'b01:   return 32'hFE00_0F80;   // S
    2'b10:   return 32'hFE00_0F80;   // B
    default: return 32'hFFFF_F000;   // J
  endcase
endfunction

task automatic run_case(input int imm, input logic [1:0] fmt);
  logic [31:0] noise;
  noise  = $urandom & ~imm_mask(fmt);
  instr  = encode(imm, fmt) | noise;
  immSrc = fmt;
  #1;
  check(immExt, imm, $sformatf("fmt=%b imm=%0d", fmt, imm));
endtask

typedef struct {
  logic [31:0] instr;
  logic [1:0]  fmt;
  logic [31:0] expected;
  string       desc;
} kat_t;

kat_t kat [13];

initial begin
  kat[0]  = '{instr: 32'hfff00293, fmt: 2'b00, expected: 32'hffffffff, desc: "addi x5,x0,-1"};
  kat[1]  = '{instr: 32'h00a00293, fmt: 2'b00, expected: 32'h0000000a, desc: "addi x5,x0,10"};
  kat[2]  = '{instr: 32'h00612423, fmt: 2'b01, expected: 32'h00000008, desc: "sw x6,8(x2)"};
  kat[3]  = '{instr: 32'hfe628ce3, fmt: 2'b10, expected: 32'hfffffff8, desc: "beq x5,x6,-8"};
  kat[4]  = '{instr: 32'h008000ef, fmt: 2'b11, expected: 32'h00000008, desc: "jal x1,8"};
  kat[5]  = '{instr: 32'h7ff00000, fmt: 2'b00, expected: 32'h000007ff, desc: "I max +2047"};
  kat[6]  = '{instr: 32'h80000000, fmt: 2'b00, expected: 32'hfffff800, desc: "I min -2048"};
  kat[7]  = '{instr: 32'h7e000f80, fmt: 2'b01, expected: 32'h000007ff, desc: "S max +2047"};
  kat[8]  = '{instr: 32'h80000000, fmt: 2'b01, expected: 32'hfffff800, desc: "S min -2048"};
  kat[9]  = '{instr: 32'h7e000f80, fmt: 2'b10, expected: 32'h00000ffe, desc: "B max +4094"};
  kat[10] = '{instr: 32'h80000000, fmt: 2'b10, expected: 32'hfffff000, desc: "B min -4096"};
  kat[11] = '{instr: 32'h7ffff000, fmt: 2'b11, expected: 32'h000ffffe, desc: "J max +1048574"};
  kat[12] = '{instr: 32'h80000000, fmt: 2'b11, expected: 32'hfff00000, desc: "J min -1048576"};

  foreach (kat[i]) begin
    instr  = kat[i].instr;
    immSrc = kat[i].fmt;
    #1;
    check(immExt, kat[i].expected, $sformatf("KAT %0d (%s)", i, kat[i].desc));
  end

  for (int imm = -2048; imm <= 2047; imm++) begin
    run_case(imm, 2'b00);     // I
    run_case(imm, 2'b01);     // S
  end

  for (int imm = -4096; imm <= 4094; imm += 2)
    run_case(imm, 2'b10);     // B (even only)

  repeat (20000) begin
    logic [31:0] r;
    int          imm;
    r = $urandom;
    r[0] = 1'b0;
    imm = $signed({r[20:0], 11'b0}) >>> 11;   // sign-extend 21 bits
    run_case(imm, 2'b11);
  end

  if (errors != 0) $display("FAIL: %0d errors", errors);
  else             $display("PASS");
  $finish;
end

initial begin
  #10_000_000;
  $error("Timeout");
  $finish;
end

endmodule
