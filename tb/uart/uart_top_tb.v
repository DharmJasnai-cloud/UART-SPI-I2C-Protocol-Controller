
`timescale 1ns/1ps

module uart_top_tb;

    reg clk;
    reg rst;
    reg wr_en;
    reg [7:0] data_in;
    reg rx;

    wire busy;
    wire tx;
    wire [7:0] data_out;
    wire data_valid;

    integer test_num;
    integer errors;

    reg [7:0] test_data [0:4];

    localparam integer CLK_FREQ = 1_000_000;
    localparam integer BAUD_RATE = 10_000;
    localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    // Integrated UART: transmitter + receiver
    uart_top #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) dut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .data_in(data_in),
        .rx(rx),
        .busy(busy),
        .tx(tx),
        .data_out(data_out),
        .data_valid(data_valid)
    );

    // 1 MHz clock
    always #500 clk = ~clk;

    // Send one serial bit to receiver
    task send_rx_bit;
        input bit_value;
        begin
            rx = bit_value;
            repeat(CLKS_PER_BIT) @(posedge clk);
        end
    endtask

    // Send one complete UART byte to receiver
    task send_rx_byte;
        input [7:0] value;
        integer bit_num;
        begin
            send_rx_bit(1'b0); // Start bit

            for (bit_num = 0; bit_num < 8; bit_num = bit_num + 1)
                send_rx_bit(value[bit_num]);

            send_rx_bit(1'b1); // Stop bit
        end
    endtask

    // Check received byte
    task check_rx_byte;
        input [7:0] expected;
        begin
            wait(data_valid === 1'b1);
            #1;

            if (data_out === expected) begin
                $display("PASS: RX received %h", expected);
            end else begin
                $display("FAIL: RX expected %h, got %h",
                         expected, data_out);
                errors = errors + 1;
            end

            @(posedge clk);
        end
    endtask

    // Transmit one byte and check serial output
    task transmit_byte;
        input [7:0] value;
        integer bit_num;
        begin
            @(negedge clk);
            data_in = value;
            wr_en = 1'b1;

            @(posedge clk);
            #1;
            wr_en = 1'b0;

            if (busy !== 1'b1) begin
                $display("FAIL: TX busy not asserted for %h", value);
                errors = errors + 1;
            end

            // Check start bit
            @(posedge dut.baud_tick);
            @(posedge clk);
            #1;

            if (tx !== 1'b0) begin
                $display("FAIL: TX start bit for %h", value);
                errors = errors + 1;
            end

            // Check data bits, LSB first
            for (bit_num = 0; bit_num < 8; bit_num = bit_num + 1) begin
                @(posedge dut.baud_tick);
                @(posedge clk);
                #1;

                if (tx !== value[bit_num]) begin
                    $display("FAIL: TX %h bit %0d", value, bit_num);
                    errors = errors + 1;
                end
            end

            // Check stop bit
            @(posedge dut.baud_tick);
            @(posedge clk);
            #1;

            if (tx !== 1'b1) begin
                $display("FAIL: TX stop bit for %h", value);
                errors = errors + 1;
            end

            if (busy !== 1'b0) begin
                $display("FAIL: TX busy did not clear for %h", value);
                errors = errors + 1;
            end

            if (errors == 0)
                $display("PASS: TX transmitted %h", value);
        end
    endtask

    initial begin
        $dumpfile("sim/waveforms/uart_top.vcd");
        $dumpvars(0, uart_top_tb);

        clk = 0;
        rst = 1;
        wr_en = 0;
        data_in = 0;
        rx = 1;
        errors = 0;

        test_data[0] = 8'h00;
        test_data[1] = 8'hFF;
        test_data[2] = 8'h55;
        test_data[3] = 8'hAA;
        test_data[4] = 8'hA5;

        repeat(5) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // TX tests
        $display("\n===== UART TRANSMITTER TESTS =====");

        for (test_num = 0; test_num < 5; test_num = test_num + 1) begin
            transmit_byte(test_data[test_num]);
        end

        // RX tests
        $display("\n===== UART RECEIVER TESTS =====");

        for (test_num = 0; test_num < 5; test_num = test_num + 1) begin
            fork
                send_rx_byte(test_data[test_num]);
                check_rx_byte(test_data[test_num]);
            join
        end

        // Full-duplex test: transmit and receive different bytes
        $display("\n===== FULL DUPLEX TEST =====");

        fork
    transmit_byte(8'hC3);

    begin
        fork
            send_rx_byte(8'h3C);
            check_rx_byte(8'h3C);
        join
    end
join
        if (errors == 0)
            $display("\nALL INTEGRATED UART TESTS PASSED");
        else
            $display("\nUART TESTS FAILED: %0d errors", errors);

        #20;
        $finish;
    end

endmodule
