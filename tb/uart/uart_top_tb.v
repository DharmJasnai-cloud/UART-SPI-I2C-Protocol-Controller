
`timescale 1ns/1ps

module uart_top_tb;

    reg clk;
    reg rst;
    reg wr_en;
    reg [7:0] data_in;

    wire busy;
    wire tx;

    integer i;
    integer test_num;

    reg [7:0] test_data [0:4];

    // Complete UART system
    uart_top #(
        .CLK_FREQ(1_000_000),
        .BAUD_RATE(10_000)
    ) dut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .data_in(data_in),
        .busy(busy),
        .tx(tx)
    );

    // 1 MHz clock
    always #500 clk = ~clk;

    // Wait for baud tick and transmitter update
    task wait_baud_tick;
        begin
            @(posedge dut.baud_tick);
            @(posedge clk);
            #1;
        end
    endtask

    // Transmit and verify one byte
    task transmit_byte;
        input [7:0] test_value;
        integer bit_num;
        begin

            // Apply input data
            @(negedge clk);
            data_in = test_value;
            wr_en = 1'b1;

            @(posedge clk);
            #1;
            wr_en = 1'b0;

            if (busy === 1'b1)
                $display("PASS: Busy HIGH for %h", test_value);
            else
                $display("FAIL: Busy HIGH for %h", test_value);

            // Check start bit
            wait_baud_tick();

            if (tx === 1'b0)
                $display("PASS: Start bit for %h", test_value);
            else
                $display("FAIL: Start bit for %h", test_value);

            // Check 8 data bits, LSB first
            for (bit_num = 0; bit_num < 8; bit_num = bit_num + 1) begin

                wait_baud_tick();

                if (tx === test_value[bit_num])
                    $display("PASS: %h Data bit %0d = %b",
                             test_value, bit_num, tx);
                else
                    $display("FAIL: %h Data bit %0d",
                             test_value, bit_num);

            end

            // Check stop bit
            wait_baud_tick();

            if (tx === 1'b1)
                $display("PASS: Stop bit for %h", test_value);
            else
                $display("FAIL: Stop bit for %h", test_value);

            // Check transmitter becomes idle
            if (busy === 1'b0)
                $display("PASS: Busy LOW for %h", test_value);
            else
                $display("FAIL: Busy LOW for %h", test_value);

        end
    endtask

    initial begin

        $dumpfile("sim/waveforms/uart_top.vcd");
        $dumpvars(0, uart_top_tb);

        clk = 0;
        rst = 1;
        wr_en = 0;
        data_in = 8'h00;

        // Test data patterns
        test_data[0] = 8'h00;
        test_data[1] = 8'hFF;
        test_data[2] = 8'h55;
        test_data[3] = 8'hAA;
        test_data[4] = 8'hA5;

        // Apply reset
        repeat(2) @(posedge clk);
        #1;
        rst = 0;

        // Test all five data patterns
        for (test_num = 0; test_num < 5; test_num = test_num + 1) begin

            $display("\nStarting UART test %0d: Data = %h",
                     test_num + 1, test_data[test_num]);

            transmit_byte(test_data[test_num]);

        end

        $display("\nAll UART data pattern tests completed");

        #20;
        $finish;

    end

endmodule

