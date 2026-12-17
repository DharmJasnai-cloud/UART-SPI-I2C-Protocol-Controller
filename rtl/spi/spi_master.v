`timescale 1ns/1ps
module spi_master (
    input wire clk,
    input wire rst,
    input wire start,

    input wire [7:0] tx_data,
    input wire miso,

    output reg [7:0] rx_data,
    output reg mosi,
    output reg sclk,
    output reg cs_n,
    output reg busy,
    output reg done
);

    // FSM state declaration
    localparam IDLE     = 2'b00,
               TRANSFER = 2'b01,
               DONE     = 2'b10;

    reg [1:0] state;

    // Transmit and receive shift registers
    reg [6:0] tx_shift;
    reg [7:0] rx_shift;

    // Counts the 8 transferred bits
    reg [2:0] bit_count;

    always @(posedge clk) begin

        if (rst) begin
            state     <= IDLE;

            tx_shift  <= 7'b0;
            rx_shift  <= 8'b0;
            rx_data   <= 8'b0;
            bit_count <= 3'b0;

            mosi      <= 1'b0;
            sclk      <= 1'b0;
            cs_n      <= 1'b1;
            busy      <= 1'b0;
            done      <= 1'b0;
        end

        else begin

            done <= 1'b0;

            case (state)

                // IDLE STATE
                IDLE: begin

                    sclk <= 1'b0;
                    cs_n <= 1'b1;
                    busy <= 1'b0;
                    mosi <= 1'b0;

                    if (start) begin

                        // Load the remaining 7 bits
                        tx_shift <= tx_data[6:0];

                        // Clear receive register
                        rx_shift <= 8'b0;

                        bit_count <= 3'b0;

                        // Transmit first bit directly
                        mosi <= tx_data[7];

                        cs_n <= 1'b0;
                        busy <= 1'b1;

                        state <= TRANSFER;

                    end
                end

                // TRANSFER STATE
                TRANSFER: begin

                    busy <= 1'b1;

                    // Toggle SPI clock
                    sclk <= ~sclk;

                    if (sclk == 1'b0) begin

                        // Rising edge: receive one bit
                         rx_shift <= {rx_shift[6:0], miso};

                    end
                    else begin

                        // Falling edge: transmit next bit
                        if (bit_count == 3'd7) begin
                            state <= DONE;
                        end

                        else begin

                            tx_shift <= {tx_shift[5:0], 1'b0};
                            mosi <= tx_shift[6];
                            bit_count <= bit_count + 1'b1;

                        end
                    end
                end

                // DONE STATE
                DONE: begin

                    rx_data <= rx_shift;

                    sclk <= 1'b0;
                    mosi <= 1'b0;
                    cs_n <= 1'b1;

                    busy <= 1'b0;
                    done <= 1'b1;

                    state <= IDLE;

                end

                // DEFAULT STATE
                default: begin

                    state <= IDLE;

                    tx_shift <= 7'b0;
                    rx_shift <= 8'b0;
                    bit_count <= 3'b0;

                    sclk <= 1'b0;
                    mosi <= 1'b0;
                    cs_n <= 1'b1;

                    busy <= 1'b0;
                    done <= 1'b0;

                end

            endcase
        end
    end

endmodule
