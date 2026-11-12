`timescale 1ns / 1ps
`default_nettype none

module riscv_top(
  input  wire       clk,
  input  wire       reset,
  output wire [3:0] led
);

wire [31:0] pc, pcNext, pcPlus4, pcTarget;
wire [31:0] instr;
wire [31:0] rd1, rd2, immExt;
wire [31:0] srcB, aluResult, readData, rdData, result;
wire        zero, pcSrc;
wire        regWrite, aluSrc, memWrite;
wire [1:0]  immSrc, resultSrc;
wire [3:0]  aluControl;

// ---------------- Memory-mapped LED register ----------------
localparam [31:0] LED_ADDR = 32'hF000_0000;

reg [3:0] led_reg;                                  // declared before use

wire isLed  = (aluResult == LED_ADDR);
wire dmemWE = memWrite & ~isLed;                    // LED stores must not alias into RAM
wire ledWE  = memWrite &  isLed;

always @(posedge clk) begin
  if (reset)      led_reg <= 4'b0;
  else if (ledWE) led_reg <= rd2[3:0];
end

assign led    = led_reg;
assign rdData = isLed ? {28'b0, led_reg} : readData;   // lw from the LED address reads it back

// ---------------- Datapath ----------------
instruction_mem imem (.A(pc), .RD(instr));

register_file reg_file (.clk(clk), .A1(instr[19:15]), .A2(instr[24:20]), .A3(instr[11:7]),
                        .WD3(result), .RD1(rd1), .RD2(rd2), .WE3(regWrite));

alu alu_inst (.srcA(rd1), .srcB(srcB), .aluControl(aluControl), .aluResult(aluResult), .zero(zero));

mux2 alu_mux (.a(rd2), .b(immExt), .sel(aluSrc), .out(srcB));

data_memory data_mem (.clk(clk), .A(aluResult), .WD(rd2), .WE(dmemWE), .RD(readData));

extend ext (.instruction(instr), .immSrc(immSrc), .immExt(immExt));

mux2 pc_mux (.a(pcPlus4), .b(pcTarget), .sel(pcSrc), .out(pcNext));

pc_register pc_reg (.clk(clk), .reset(reset), .PCNext(pcNext), .PC(pc));

mux4 alu_result_mux (.a(aluResult), .b(rdData), .c(pcPlus4), .d(32'b0), .sel(resultSrc), .out(result));

control_unit control (.op(instr[6:0]), .funct3(instr[14:12]), .funct7_5(instr[30]), .zero(zero),
                      .regWrite(regWrite), .immSrc(immSrc), .aluSrc(aluSrc), .memWrite(memWrite),
                      .resultSrc(resultSrc), .aluControl(aluControl), .pcSrc(pcSrc));

pc_plus_4_addr pc_plus_4 (.PC(pc), .PCNext(pcPlus4));

pc_target_addr pc_target (.PC(pc), .immExt(immExt), .PCTarget(pcTarget));

endmodule
`default_nettype wire