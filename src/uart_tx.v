/*
 * UART TX, 8N1, LSB first. Uses external baud tick (16x per bit).
 * On send: start=0, 8 data bits, stop=1. Outputs tx_busy and tx_done.
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module uart_tx (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick,
    input  wire       send,
    input  wire [7:0] data,
    output reg        tx,
    output reg        busy,
    output reg        done
);

  localparam IDLE = 0;
  localparam START = 1;
  localparam DATA = 2;
  localparam STOP = 3;

  reg [1:0] state;
  reg [3:0] bit_count;
  reg [2:0] byte_count;
  reg [7:0] shift;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      state     <= IDLE;
      bit_count <= 0;
      byte_count <= 0;
      tx        <= 1;
      busy      <= 0;
      done      <= 0;
    end else begin
      done <= 0;
      if (state == IDLE) begin
        tx   <= 1;
        busy <= 0;
        if (send) begin
          busy  <= 1;
          shift <= data;
          state <= START;
          bit_count <= 0;
        end
      end else if (tick) begin
        case (state)
          START: begin
            tx <= 0;
            if (bit_count == 4'd15) begin
              state     <= DATA;
              bit_count <= 0;
              byte_count <= 0;
            end else
              bit_count <= bit_count + 1;
          end
          DATA: begin
            tx <= shift[0];
            if (bit_count == 4'd15) begin
              shift <= {1'b0, shift[7:1]};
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
            tx <= 1;
            if (bit_count == 4'd15) begin
              busy <= 0;
              done <= 1;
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
