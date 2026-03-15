`default_nettype none
`timescale 1ns / 1ps

/* Testbench: synchronous UART sender drives DUT RX (uio_in[0]); Cocotb drives send_trigger/send_byte_data. */
module tb ();

  initial begin
    $dumpfile("tb.fst");
    $dumpvars(0, tb);
    #1;
  end

  reg clk;
  reg rst_n;
  reg ena;
  reg [7:0] ui_in;
  reg       send_trigger;
  reg [7:0] send_byte_data;
  wire      send_busy;
  wire      rx_line;
  wire [7:0] uio_in = {7'b1111111, rx_line};
  wire [7:0] uo_out;
  wire [7:0] uio_out;
  wire [7:0] uio_oe;

`ifdef GL_TEST
  // GL: match synthesized baud rate (50 MHz / 115200, BIT_PERIOD=27 -> 16*27=432 cycles/bit)
  uart_tb_sender #(.CYCLES_PER_BIT(432)) u_sender (
`else
  uart_tb_sender u_sender (
`endif
    .clk(clk),
    .rst_n(rst_n),
    .trigger(send_trigger),
    .data(send_byte_data),
    .tx(rx_line),
    .busy(send_busy)
  );

`ifdef GL_TEST
  tt_um_uart_alu user_project (
`else
  tt_um_uart_alu #(.CLK_HZ(100_000), .BAUD(4800)) user_project (
`endif
      .ui_in  (ui_in),
      .uo_out (uo_out),
      .uio_in (uio_in),
      .uio_out(uio_out),
      .uio_oe (uio_oe),
      .ena    (ena),
      .clk    (clk),
      .rst_n  (rst_n)
  );

endmodule
