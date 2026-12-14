
`timescale 1ns/1ps

module uart_top #(
    parameter integer CLK_FREQ = 50_000_000,
    parameter integer BAUD_RATE = 9600
)(
    input wire clk,
    input wire rst,

    // Transmitter inputs
    input wire wr_en,
    input wire [7:0] data_in,

    // Receiver input
    input wire rx,

    // Transmitter outputs
    output wire busy,
    output wire tx,

    // Receiver outputs
    output wire [7:0] data_out,
    output wire data_valid
);

    // Internal baud tick for transmitter
    wire baud_tick;

    // Baud rate generator
    baud_rate_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) baud_gen (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );

    // UART transmitter
    uart_transmitter uart_tx (
        .clk(clk),
        .wr_en(wr_en),
        .en(baud_tick),
        .rst(rst),
        .data_in(data_in),
        .busy(busy),
        .tx(tx)
    );

    // UART receiver
    uart_receiver #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uart_rx (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .data_out(data_out),
        .data_valid(data_valid)
    );

endmodule

