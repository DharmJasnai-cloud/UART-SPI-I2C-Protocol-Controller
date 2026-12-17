`timescale 1ns/1ps

module spi_slave (
    input  wire       rst,
    input  wire       sclk,
    input  wire       cs_n,
    input  wire       mosi,
    input  wire [7:0] tx_data,

    output wire       miso,
    output reg  [7:0] rx_data,
    output reg        data_valid
);

    reg [6:0] rx_shift;
    reg [2:0] rx_count;
    reg [2:0] tx_count;

    assign miso = (!cs_n && !rst) ? tx_data[3'd7 - tx_count] : 1'b0;

    // Reset transmit position when the slave is deselected.
    always @(negedge sclk) begin
        if (cs_n)
            tx_count <= 3'd0;
        else if (tx_count < 3'd7)
            tx_count <= tx_count + 1'b1;
    end

    // Receive on rising SCLK; chip select is checked synchronously.
    always @(posedge sclk or posedge rst) begin
        if (rst) begin
            rx_shift   <= 7'd0;
            rx_count   <= 3'd0;
            rx_data    <= 8'd0;
            data_valid <= 1'b0;
        end else if (cs_n) begin
            rx_shift   <= 7'd0;
            rx_count   <= 3'd0;
            data_valid <= 1'b0;
        end else begin
            data_valid <= 1'b0;
            rx_shift <= {rx_shift[5:0], mosi};

            if (rx_count == 3'd7) begin
                rx_data <= {rx_shift, mosi};
                data_valid <= 1'b1;
                rx_count <= 3'd0;
            end else begin
                rx_count <= rx_count + 1'b1;
            end
        end
    end

endmodule
