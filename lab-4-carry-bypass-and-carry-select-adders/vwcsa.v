`timescale 1ns / 1ps

// N must end on a complete stage: 4, 9, 15, 22, 30, ..., 60, ..., 130.
// Later carry-select stages span more bits. Their candidate sums can develop while the incoming carry traverses earlier stages.
module vwcsa #(parameter N = 60)(
    input [N-1:0] A, B,
    input Cin,
    output [N-1:0] Sum,
    output Cout
);
    function integer stage_count;
        input integer width;
        integer total, k;
        begin
            total = 0;
            k = 4;
            stage_count = 0;
            while (total < width) begin
                total = total + k;
                k = k + 1;
                stage_count = stage_count + 1;
            end
        end
    endfunction

    localparam S = stage_count(N);
    wire [S:0] carry;
    // Seed the first stage with the external carry so the design also supports add-with-carry.
    assign carry[0] = Cin;
    assign Cout = carry[S];

    genvar i;
    generate
        for (i = 0; i < S; i = i + 1) begin : stages
            localparam K = 4 + i;
            // LOW is the sum of the earlier stage widths (4, 5, ...); this stage starts immediately above them.
            localparam LOW = i*(i+7)/2;
            carry_select_stage #(K) stage_adder(
                A[LOW +: K], B[LOW +: K], carry[i],
                Sum[LOW +: K], carry[i+1]);
        end
    endgenerate
endmodule

// Input sampled on edge t appears at the output on edge t+1.
// Register both sides of the variable-width adder so the timed path uses the same boundaries as the other architectures.
module vwcsa_registered(
    input clk,
    input [59:0] A, B,
    input Cin,
    output reg [59:0] Sum,
    output reg Cout
);
    reg [59:0] A_reg, B_reg;
    reg Cin_reg;
    wire [59:0] sum_wire;
    wire cout_wire;
    vwcsa #(60) core(A_reg, B_reg, Cin_reg, sum_wire, cout_wire);
    always @(posedge clk) begin
        A_reg <= A;
        B_reg <= B;
        Cin_reg <= Cin;
        Sum <= sum_wire;
        Cout <= cout_wire;
    end
endmodule
