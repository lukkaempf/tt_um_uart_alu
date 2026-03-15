`default_nettype none
`timescale 1ns / 1ps

module tb_uart ();
  reg clk;
  reg rst_n;
  reg send;
  reg [7:0] data_in;
  wire [7:0] data_out;
  wire valid_out;
  wire busy;
  wire done;
  wire tx;
  wire rx;

  assign rx = tx;

  wire tick;
  baud_gen #(.BIT_PERIOD(10)) baud (
    .clk(clk),
    .rst_n(rst_n),
    .enable(1'b1),
    .tick(tick)
  );

  uart_tx utx (
    .clk(clk),
    .rst_n(rst_n),
    .tick(tick),
    .send(send),
    .data(data_in),
    .tx(tx),
    .busy(busy),
    .done(done)
  );

  uart_rx urx (
    .clk(clk),
    .rst_n(rst_n),
    .tick(tick),
    .rx(rx),
    .data(data_out),
    .valid(valid_out)
  );

  initial begin
    $dumpfile("tb_uart.fst");
    $dumpvars(0, tb_uart);
  end
endmodule
