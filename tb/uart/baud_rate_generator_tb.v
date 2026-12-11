`timescale 1ns/1ps

module baud_rate_generator_tb;

    reg clk;
    reg rst;
    wire baud_tick;

    integer cycles_since_tick;
    integer tick_count;

    // Device Under Test
    baud_rate_generator #(
        .CLK_FREQ(1_000_000),
        .BAUD_RATE(10_000)
    ) dut (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );

    // 1 MHz clock: 1000 ns period
    always #500 clk = ~clk;

    initial begin

        $dumpfile("sim/waveforms/baud_rate_generator.vcd");
        $dumpvars(0, baud_rate_generator_tb);

        clk = 0;
        rst = 1;
        cycles_since_tick = 0;
        tick_count = 0;

        // Apply reset
        repeat(2) @(posedge clk);
        #1;
        rst = 0;

        // Check three baud ticks
        while (tick_count < 3) begin

            @(posedge clk);
            #1;

            cycles_since_tick = cycles_since_tick + 1;

            if (baud_tick) begin

                tick_count = tick_count + 1;

                if (cycles_since_tick == 100)
                    $display("PASS: Baud tick %0d after 100 cycles", tick_count);
                else
                    $display("FAIL: Expected 100 cycles, got %0d",
                             cycles_since_tick);

                cycles_since_tick = 0;

            end
        end

        $display("Baud rate generator test completed");

        #20;
        $finish;

    end

endmodule
