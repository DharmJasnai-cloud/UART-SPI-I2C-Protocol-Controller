`timescale 1ns/1ps

module protocol_controller_tb;

    localparam UART_SELECT = 2'b00;
    localparam SPI_SELECT  = 2'b01;
    localparam I2C_SELECT  = 2'b10;

    reg clk = 0;
    reg rst = 0;
    reg [1:0] protocol_select = UART_SELECT;

    // UART
    reg uart_wr_en = 0;
    reg [7:0] uart_data_in = 8'hA5;
    wire uart_tx;
    wire uart_busy;
    wire [7:0] uart_data_out;
    wire uart_data_valid;

    // UART loopback
    wire uart_rx = uart_tx;

    // SPI
    reg spi_start = 0;
    reg [7:0] spi_master_tx = 8'hA5;
    reg [7:0] spi_slave_tx = 8'h3C;
    wire [7:0] spi_master_rx;
    wire [7:0] spi_slave_rx;
    wire spi_mosi, spi_miso, spi_sclk, spi_cs_n;
    wire spi_busy, spi_done, spi_slave_data_valid;

    // I2C
    reg i2c_start = 0;
    reg [6:0] i2c_slave_addr = 7'h50;
    reg i2c_rw = 0;
    reg [7:0] i2c_write_data = 8'hA5;
    wire [7:0] i2c_read_data;
    wire i2c_scl, i2c_sda_drive_low;
    wire i2c_busy, i2c_done, i2c_ack_error;

    reg slave_sda_low = 0;
    reg [7:0] slave_read_data = 8'h3C;

    wire i2c_sda_in =
        (i2c_sda_drive_low || slave_sda_low) ? 1'b0 : 1'b1;

    integer errors = 0;
    reg spi_slave_valid_seen = 0;

    always @(posedge spi_slave_data_valid)
        spi_slave_valid_seen = 1;

    always #5 clk = ~clk;

    protocol_controller_top #(
        .CLK_FREQ(100_000),
        .UART_BAUD(10_000),
        .I2C_FREQ(10_000)
    ) dut (
        .clk(clk),
        .rst(rst),
        .protocol_select(protocol_select),

        .uart_wr_en(uart_wr_en),
        .uart_data_in(uart_data_in),
        .uart_rx(uart_rx),
        .uart_tx(uart_tx),
        .uart_busy(uart_busy),
        .uart_data_out(uart_data_out),
        .uart_data_valid(uart_data_valid),

        .spi_start(spi_start),
        .spi_master_tx(spi_master_tx),
        .spi_slave_tx(spi_slave_tx),
        .spi_master_rx(spi_master_rx),
        .spi_slave_rx(spi_slave_rx),
        .spi_mosi(spi_mosi),
        .spi_miso(spi_miso),
        .spi_sclk(spi_sclk),
        .spi_cs_n(spi_cs_n),
        .spi_busy(spi_busy),
        .spi_done(spi_done),
        .spi_slave_data_valid(spi_slave_data_valid),

        .i2c_start(i2c_start),
        .i2c_slave_addr(i2c_slave_addr),
        .i2c_rw(i2c_rw),
        .i2c_write_data(i2c_write_data),
        .i2c_sda_in(i2c_sda_in),
        .i2c_scl(i2c_scl),
        .i2c_sda_drive_low(i2c_sda_drive_low),
        .i2c_read_data(i2c_read_data),
        .i2c_busy(i2c_busy),
        .i2c_done(i2c_done),
        .i2c_ack_error(i2c_ack_error)
    );

    // Behavioral I2C slave model.
    // ACK address/write bytes and return 0x3C during reads.
    always @(negedge i2c_scl) begin
        if (rst || !i2c_busy) begin
            slave_sda_low = 0;
        end else begin
            case (dut.i2c_inst.master_inst.state)
                4'd5: slave_sda_low = 1'b1;
                4'd7: slave_sda_low = 1'b1;
                4'd8: slave_sda_low =
                    ~slave_read_data[7-dut.i2c_inst.master_inst.bit_count];
                default: slave_sda_low = 1'b0;
            endcase
        end
    end

    initial begin
        $dumpfile("sim/waveforms/protocol_controller.vcd");
        $dumpvars(0, protocol_controller_tb);

        #1 rst = 1;
        #19 rst = 0;

        // ------------------------------------------------
        // UART LOOPBACK
        // ------------------------------------------------
        $display("\n========== UART TEST ==========");
        protocol_select = UART_SELECT;

        @(negedge clk);
        uart_wr_en = 1;
        @(negedge clk);
        uart_wr_en = 0;

        wait(uart_data_valid);
        #1;

        $display("UART sent=%h received=%h",
                 uart_data_in, uart_data_out);

        if (uart_data_out !== uart_data_in) begin
            $display("UART TEST FAILED");
            errors = errors + 1;
        end else begin
            $display("UART TEST PASSED");
        end

        // ------------------------------------------------
        // SPI MASTER-SLAVE
        // ------------------------------------------------
        $display("\n========== SPI TEST ==========");
        protocol_select = SPI_SELECT;

        @(negedge clk);
        spi_start = 1;
        @(negedge clk);
        spi_start = 0;

        wait(spi_done);
        #1;

        $display("SPI master sent=%h received=%h",
                 spi_master_tx, spi_master_rx);
        $display("SPI slave received=%h sent=%h",
                 spi_slave_rx, spi_slave_tx);

        if (spi_master_rx !== spi_slave_tx ||
            spi_slave_rx !== spi_master_tx ||
            !spi_slave_valid_seen) begin
            $display("SPI TEST FAILED");
            errors = errors + 1;
        end else begin
            $display("SPI TEST PASSED");
        end

        // ------------------------------------------------
        // I2C WRITE
        // ------------------------------------------------
        $display("\n========== I2C WRITE TEST ==========");
        protocol_select = I2C_SELECT;

        @(negedge clk);
        i2c_rw = 0;
        i2c_write_data = 8'hA5;
        i2c_start = 1;
        @(negedge clk);
        i2c_start = 0;

        wait(i2c_done);
        #1;

        $display("I2C write sent=%h ack_error=%b",
                 i2c_write_data, i2c_ack_error);

        if (i2c_ack_error) begin
            $display("I2C WRITE TEST FAILED");
            errors = errors + 1;
        end else begin
            $display("I2C WRITE TEST PASSED");
        end

        // ------------------------------------------------
        // I2C READ
        // ------------------------------------------------
        $display("\n========== I2C READ TEST ==========");

        @(negedge clk);
        i2c_rw = 1;
        i2c_start = 1;
        @(negedge clk);
        i2c_start = 0;

        wait(i2c_done);
        #1;

        $display("I2C read received=%h expected=3C ack_error=%b",
                 i2c_read_data, i2c_ack_error);

        if (i2c_ack_error || i2c_read_data !== 8'h3C) begin
            $display("I2C READ TEST FAILED");
            errors = errors + 1;
        end else begin
            $display("I2C READ TEST PASSED");
        end

        // ------------------------------------------------
        // FINAL RESULT
        // ------------------------------------------------
        $display("\n================================");
        if (errors == 0)
            $display("ALL PROTOCOL INTEGRATION TESTS PASSED");
        else
            $display("INTEGRATION FAILED: %0d error(s)", errors);
        $display("================================");

        $finish;
    end

    initial begin
        #2_000_000;
        $display("TIMEOUT: integration test did not complete");
        $finish;
    end

endmodule
