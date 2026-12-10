`timescale 1ns / 1ps

// Carry bypass adder: N must be a positive multiple of 4.
// Each block computes a local ripple carry; the bypass selector can pass the incoming carry directly across the block.
module cba #(parameter N = 60)(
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
            wire ripple_cout, propagate;
            adder4 block_adder(.A(A[4*i +: 4]), .B(B[4*i +: 4]),
                .Cin(carry[i]), .Sum(Sum[4*i +: 4]), .Cout(ripple_cout));
            // The reduction AND is high only if every bit passes a carry through this block.
            assign propagate = &(A[4*i +: 4] ^ B[4*i +: 4]);
            assign carry[i+1] = propagate ? carry[i] : ripple_cout;
        end
    endgenerate
endmodule

// Implementation top: input registers -> 60-bit adder -> output registers.
// An input sampled on one rising edge produces its output on the next edge.
// Input and output registers bracket the carry-bypass logic so Vivado can measure the register-to-register setup path.
module cba_registered(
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
    cba #(60) core(A_reg, B_reg, Cin_reg, sum_wire, cout_wire);
    always @(posedge clk) begin
        A_reg <= A;
        B_reg <= B;
        Cin_reg <= Cin;
        Sum <= sum_wire;
        Cout <= cout_wire;
    end
endmodule

// Separate board top: SW15:8 = A, SW7:0 = B, LED8 = carry.
// The sixteen switches supply two eight-bit operands. Eight LEDs show the sum and a ninth shows overflow into bit 8.
module cba_board(input [15:0] SW, output [15:0] LED);
    cba #(8) core(.A(SW[15:8]), .B(SW[7:0]), .Cin(1'b0),
                 .Sum(LED[7:0]), .Cout(LED[8]));
    assign LED[15:9] = 7'b0;
endmodule
