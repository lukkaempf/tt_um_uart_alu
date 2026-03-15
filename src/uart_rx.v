/*
 * UART RX, 8N1, LSB first. Uses external baud tick (16x per bit).
 * Idle=1, Start=0, 8 data bits, Stop=1.
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module uart_rx (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick,      // baud tick, 16x per bit
    input  wire       rx,
    output reg  [7:0] data,
    output reg        valid
);

  localparam IDLE = 0;
  localparam START = 1;
  localparam DATA = 2;
  localparam STOP = 3;

  reg [1:0] state;
  reg [3:0] bit_count;   // 0..15 within a bit
  reg [2:0] byte_count;   // 0..7 data bits
  reg [7:0] shift;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      state     <= IDLE;
      bit_count <= 0;
      byte_count <= 0;
      shift     <= 0;
      data      <= 0;
      valid     <= 0;
    end else begin
      valid <= 0;
      if (tick) begin
        case (state)
          IDLE: begin
            if (!rx) begin
              state     <= START;
              bit_count <= 0;
            end
          end
          START: begin
            if (bit_count == 4'd15) begin
              state     <= DATA;
              bit_count <= 0;
              byte_count <= 0;
            end else
              bit_count <= bit_count + 1;
          end
          DATA: begin
            if (bit_count == 4'd7) begin
              shift <= {rx, shift[7:1]};
              if (byte_count == 3'd7)
                data <= {rx, shift[7:1]};
            end
            if (bit_count == 4'd15) begin
              if (byte_count == 3'd7) begin
                state <= STOP;
                bit_count <= 0;
              end else begin
                byte_count <= byte_count + 1;
                bit_count <= 0;
              end
            end else
              bit_count <= bit_count + 1;
          end
          STOP: begin
            if (bit_count == 4'd15) begin
              valid <= 1;
              state <= IDLE;
            end else
              bit_count <= bit_count + 1;
          end
          default: state <= IDLE;
        endcase
      end
    end
  end

endmodule
