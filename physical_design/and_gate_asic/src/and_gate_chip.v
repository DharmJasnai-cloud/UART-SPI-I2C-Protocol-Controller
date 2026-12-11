
`timescale 1ns/1ps

module and_gate_chip (
    input wire clk,
    input wire a,
    input wire b,
    output reg y
);

    // Sample the AND result on the rising clock edge
    always @(posedge clk) begin
        y <= a & b;
    end

endmodule
