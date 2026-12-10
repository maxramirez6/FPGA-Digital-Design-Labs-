`timescale 1ns / 1ps

// Lab 2 ripple structure. N allows the variable-width stages to reuse it.
module adder4 #(parameter N = 4)(
    input [N-1:0] A, B,
    input Cin,
    output [N-1:0] Sum,
    output Cout
);
    wire [N:0] carry;
    assign carry[0] = Cin;
    assign Cout = carry[N];

    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : bits
            adder_1 fa(.A(A[i]), .B(B[i]), .Cin(carry[i]),
                       .Sum(Sum[i]), .Cout(carry[i+1]));
        end
    endgenerate
endmodule
