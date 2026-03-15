/*
 * UART-ALU processor top: receives opcode + A + B via UART, sends result.
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_uart_alu #(
    parameter CLK_HZ = 50_000_000,
    parameter BAUD   = 115200
) (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

  localparam BIT_PERIOD = (CLK_HZ / (16 * BAUD)) > 0 ? (CLK_HZ / (16 * BAUD)) : 1;

  reg [1:0] rx_sync;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) rx_sync <= 2'b11;
    else        rx_sync <= {rx_sync[0], uio_in[0]};
  wire rx = rx_sync[1];
  wire tick;
  wire [7:0] rx_data;
  wire rx_valid;
  wire [7:0] alu_result;
  wire [2:0] opcode;
  wire [7:0] alu_a, alu_b;
  wire [7:0] tx_data;
  wire tx_send;
  wire tx_done;
  wire tx_line;

  assign uo_out  = 8'd0;
  assign uio_out = {6'd0, tx_line, 1'b0};
  assign uio_oe  = 8'b0000_0010;

  baud_gen #(.BIT_PERIOD(BIT_PERIOD)) baud (
    .clk(clk),
    .rst_n(rst_n),
    .enable(ena),
    .tick(tick)
  );

  uart_rx urx (
    .clk(clk),
    .rst_n(rst_n),
    .tick(tick),
    .rx(rx),
    .data(rx_data),
    .valid(rx_valid)
  );

  // Feed current result when send is asserted (tx_data is updated same cycle, so use alu_result)
  wire [7:0] tx_data_in = tx_send ? alu_result : tx_data;
  uart_tx utx (
    .clk(clk),
    .rst_n(rst_n),
    .tick(tick),
    .send(tx_send),
    .data(tx_data_in),
    .tx(tx_line),
    .busy(),
    .done(tx_done)
  );

  alu alu0 (
    .opcode(opcode),
    .a(alu_a),
    .b(alu_b),
    .result(alu_result)
  );

  uart_alu_fsm fsm (
    .clk(clk),
    .rst_n(rst_n),
    .rx_valid(rx_valid),
    .rx_data(rx_data),
    .alu_result(alu_result),
    .tx_done(tx_done),
    .opcode(opcode),
    .alu_a(alu_a),
    .alu_b(alu_b),
    .tx_data(tx_data),
    .tx_send(tx_send)
  );

  wire _unused = &{ui_in, 1'b0};
endmodule
