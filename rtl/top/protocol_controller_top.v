`timescale 1ns/1ps

module protocol_controller_top #(
    parameter integer CLK_FREQ = 50_000_000,
    parameter integer UART_BAUD = 9600,
    parameter integer I2C_FREQ = 100_000
)(
    input wire clk,
    input wire rst,

    // Protocol selection
    input wire [1:0] protocol_select,

    // UART interface
    input wire uart_wr_en,
    input wire [7:0] uart_data_in,
    input wire uart_rx,
    output wire uart_tx,
    output wire uart_busy,
    output wire [7:0] uart_data_out,
    output wire uart_data_valid,

    // SPI interface
    input wire spi_start,
    input wire [7:0] spi_master_tx,
    input wire [7:0] spi_slave_tx,
    output wire [7:0] spi_master_rx,
    output wire [7:0] spi_slave_rx,
    output wire spi_mosi,
    output wire spi_miso,
    output wire spi_sclk,
    output wire spi_cs_n,
    output wire spi_busy,
    output wire spi_done,
    output wire spi_slave_data_valid,

    // I2C interface
    input wire i2c_start,
    input wire [6:0] i2c_slave_addr,
    input wire i2c_rw,
    input wire [7:0] i2c_write_data,
    input wire i2c_sda_in,
    output wire i2c_scl,
    output wire i2c_sda_drive_low,
    output wire [7:0] i2c_read_data,
    output wire i2c_busy,
    output wire i2c_done,
    output wire i2c_ack_error
);

    // Protocol selection encoding
    localparam UART_SELECT = 2'b00;
    localparam SPI_SELECT  = 2'b01;
    localparam I2C_SELECT  = 2'b10;

    // Enable requests only for the selected protocol
    wire uart_enable = (protocol_select == UART_SELECT);
    wire spi_enable  = (protocol_select == SPI_SELECT);
    wire i2c_enable  = (protocol_select == I2C_SELECT);

    // UART
    uart_top #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(UART_BAUD)
    ) uart_inst (
        .clk(clk),
        .rst(rst),
        .wr_en(uart_wr_en && uart_enable),
        .data_in(uart_data_in),
        .rx(uart_rx),
        .busy(uart_busy),
        .tx(uart_tx),
        .data_out(uart_data_out),
        .data_valid(uart_data_valid)
    );

    // SPI master + slave
    spi_top spi_inst (
        .clk(clk),
        .rst(rst),
        .start(spi_start && spi_enable),
        .master_tx(spi_master_tx),
        .slave_tx(spi_slave_tx),
        .master_rx(spi_master_rx),
        .slave_rx(spi_slave_rx),
        .mosi(spi_mosi),
        .miso(spi_miso),
        .sclk(spi_sclk),
        .cs_n(spi_cs_n),
        .busy(spi_busy),
        .done(spi_done),
        .slave_data_valid(spi_slave_data_valid)
    );

    // I2C master
    i2c_top #(
        .CLK_FREQ(CLK_FREQ),
        .I2C_FREQ(I2C_FREQ)
    ) i2c_inst (
        .clk(clk),
        .rst(rst),
        .start(i2c_start && i2c_enable),
        .slave_addr(i2c_slave_addr),
        .rw(i2c_rw),
        .write_data(i2c_write_data),
        .sda_in(i2c_sda_in),
        .scl(i2c_scl),
        .sda_drive_low(i2c_sda_drive_low),
        .read_data(i2c_read_data),
        .busy(i2c_busy),
        .done(i2c_done),
        .ack_error(i2c_ack_error)
    );

endmodule
