/*
 * Control FSM: receive 3 bytes (opcode, A, B), run ALU, send 1 byte result.
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module uart_alu_fsm (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       rx_valid,
    input  wire [7:0] rx_data,
    input  wire [7:0] alu_result,
    input  wire       tx_done,
    output reg  [2:0] opcode,
    output reg  [7:0] alu_a,
    output reg  [7:0] alu_b,
    output reg  [7:0] tx_data,
    output reg        tx_send
);

  localparam IDLE     = 0;
  localparam RX_A     = 1;
  localparam RX_B     = 2;
  localparam EXECUTE  = 3;
  localparam TX_RESULT = 4;

  reg [2:0] state;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      state   <= IDLE;
      opcode  <= 0;
      alu_a   <= 0;
      alu_b   <= 0;
      tx_data <= 0;
      tx_send <= 0;
    end else begin
      tx_send <= 0;
      case (state)
        IDLE: begin
          if (rx_valid) begin
            opcode <= rx_data[2:0];
            state  <= RX_A;
          end
        end
        RX_A: begin
          if (rx_valid) begin
            alu_a  <= rx_data;
            state  <= RX_B;
          end
        end
        RX_B: begin
          if (rx_valid) begin
            alu_b  <= rx_data;
            state  <= EXECUTE;
          end
        end
        EXECUTE: begin
          tx_data <= alu_result;
          tx_send <= 1;
          state   <= TX_RESULT;
        end
        TX_RESULT: begin
          if (tx_done) begin
            state <= IDLE;
          end
        end
        default: state <= IDLE;
      endcase
    end
  end

endmodule
