/*
 * Baud rate tick generator. Produces one pulse every BIT_PERIOD cycles.
 * For 16x oversampling, BIT_PERIOD = CLK_HZ / (16 * BAUD).
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module baud_gen #(
    parameter BIT_PERIOD = 54   // 10MHz / (16 * 115200) ~= 5.4, use 5 or 6; sim: use larger
) (
    input  wire clk,
    input  wire rst_n,
    input  wire enable,
    output reg  tick
);

  reg [15:0] count;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      count <= 0;
      tick  <= 0;
    end else if (enable) begin
      if (count >= BIT_PERIOD - 1) begin
        count <= 0;
        tick  <= 1;
      end else begin
        count <= count + 1;
        tick  <= 0;
      end
    end else begin
      count <= 0;
      tick  <= 0;
    end
  end

endmodule
