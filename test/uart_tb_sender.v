/*
 * TB-only: Drives RX line with 8N1, CYCLES_PER_BIT cycles/bit, same clock as DUT.
 * Trigger=1 + data -> send one byte; busy=1 until done.
 */
`default_nettype none

module uart_tb_sender #(
    parameter CYCLES_PER_BIT = 16
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       trigger,
    input  wire [7:0] data,
    output reg        tx,
    output reg        busy
);

  localparam START_CYCLES = CYCLES_PER_BIT + 1;
  localparam TOTAL = START_CYCLES + 8 * CYCLES_PER_BIT + CYCLES_PER_BIT;

  reg [15:0] count;
  reg [7:0] data_reg;

  wire [3:0] bit_idx = (count >= START_CYCLES) ? ((count - START_CYCLES) / CYCLES_PER_BIT) : 4'd0;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      count    <= 0;
      tx       <= 1;
      busy     <= 0;
      data_reg <= 0;
    end else if (trigger && !busy) begin
      data_reg <= data;
      count    <= 0;
      tx       <= 0;
      busy     <= 1;
    end else if (busy) begin
      if (count < START_CYCLES)
        tx <= 0;
      else if (count < START_CYCLES + 8 * CYCLES_PER_BIT)
        tx <= data_reg[bit_idx[2:0]];
      else
        tx <= 1;
      if (count == TOTAL - 1)
        busy <= 0;
      count <= count + 1;
    end else begin
      tx <= 1;
    end
  end

endmodule
