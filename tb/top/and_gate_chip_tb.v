
`timescale 1ns/1ps

module and_gate_chip_tb;

    reg clk;
    reg a;
    reg b;
    wire y;

    // Instantiate the actual hardware
    and_gate_chip dut (
        .clk(clk),
        .a(a),
        .b(b),
        .y(y)
    );

    // Generate clock: 10 ns period
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        a = 0;
        b = 0;

        // Save simulation waveform
        $dumpfile("sim/waveforms/and_gate_chip.vcd");
        $dumpvars(0, and_gate_chip_tb);

        $display("Time | A B | Y");
        $display("----------------");

        // Test 1
        @(posedge clk);
        #1;
        if (y !== 0)
            $display("FAIL: A=0 B=0");
        else
            $display("PASS: A=0 B=0 Y=%b", y);

        // Test 2
        @(negedge clk);
        a = 0; b = 1;
        @(posedge clk);
        #1;
        if (y !== 0)
            $display("FAIL: A=0 B=1");
        else
            $display("PASS: A=0 B=1 Y=%b", y);

        // Test 3
        @(negedge clk);
        a = 1; b = 0;
        @(posedge clk);
        #1;
        if (y !== 0)
            $display("FAIL: A=1 B=0");
        else
            $display("PASS: A=1 B=0 Y=%b", y);

        // Test 4
        @(negedge clk);
        a = 1; b = 1;
        @(posedge clk);
        #1;
        if (y !== 1)
            $display("FAIL: A=1 B=1");
        else
            $display("PASS: A=1 B=1 Y=%b", y);

        $display("----------------");
        $display("Clocked AND gate testing completed!");

        $finish;

    end

endmodule

