`timescale 1ns / 1ps

// One carry-select stage, reused by CSA and VWCSA.
// Compute two candidate additions in parallel. The actual carry input selects both the sum bits and the outgoing carry.
module carry_select_stage #(parameter K = 4)(
    input [K-1:0] A, B,
    input Cin,
    output [K-1:0] Sum,
    output Cout
);
    wire [K-1:0] sum0, sum1;
    wire carry0, carry1;
    adder4 #(K) add0(A, B, 1'b0, sum0, carry0);
    adder4 #(K) add1(A, B, 1'b1, sum1, carry1);
    assign Sum = Cin ? sum1 : sum0;
    assign Cout = Cin ? carry1 : carry0;
endmodule

// N must be a positive multiple of 4.
// A chain of fixed-width carry-select stages reduces the work that must wait for the previous stage's carry.
module csa #(parameter N = 60)(
    input [N-1:0] A, B,
    input Cin,
    output [N-1:0] Sum,
    output Cout
);
    wire [N/4:0] carry;
    // Seed the first stage with the external carry so the design also supports add-with-carry.
    assign carry[0] = Cin;
    assign Cout = carry[N/4];

    genvar i;
    generate
        for (i = 0; i < N/4; i = i + 1) begin : stages
            carry_select_stage #(4) stage_adder(
                A[4*i +: 4], B[4*i +: 4], carry[i],
                Sum[4*i +: 4], carry[i+1]);
        end
    endgenerate
endmodule

// Input sampled on edge t appears at the output on edge t+1.
// Capture operands on one edge and the selected sum on the following edge for a synchronous timing comparison.
module csa_registered(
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
    csa #(60) core(A_reg, B_reg, Cin_reg, sum_wire, cout_wire);
    always @(posedge clk) begin
        A_reg <= A;
        B_reg <= B;
        Cin_reg <= Cin;
        Sum <= sum_wire;
        Cout <= cout_wire;
    end
endmodule
