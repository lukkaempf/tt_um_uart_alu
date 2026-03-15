/*
 * 8-bit ALU for UART processor.
 * Opcodes: NOP, ADD, SUB, AND, OR, XOR, SHL, SHR.
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module alu (
    input  wire [2:0] opcode,   // 0=NOP, 1=ADD, 2=SUB, 3=AND, 4=OR, 5=XOR, 6=SHL, 7=SHR
    input  wire [7:0] a,
    input  wire [7:0] b,
    output wire [7:0] result
);

  reg [7:0] res;
  assign result = res;

  always @(*) begin
    case (opcode)
      3'd0: res = 8'd0;                    // NOP -> 0
      3'd1: res = a + b;                  // ADD
      3'd2: res = a - b;                  // SUB
      3'd3: res = a & b;                  // AND
      3'd4: res = a | b;                  // OR
      3'd5: res = a ^ b;                  // XOR
      3'd6: res = a << b[2:0];            // SHL (shift count 0..7)
      3'd7: res = a >> b[2:0];            // SHR
      default: res = 8'd0;
    endcase
  end

endmodule
