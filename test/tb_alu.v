`default_nettype none
`timescale 1ns / 1ps

module tb_alu (
  input  wire       clk,
  input  wire [2:0] opcode,
  input  wire [7:0] a,
  input  wire [7:0] b,
  output wire [7:0] result
);

  alu uut (
    .opcode(opcode),
    .a(a),
    .b(b),
    .result(result)
  );

  initial begin
    $dumpfile("tb_alu.fst");
    $dumpvars(0, tb_alu);
  end
endmodule
