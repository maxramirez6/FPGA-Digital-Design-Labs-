`timescale 1ns / 1ps

// Lab 2 full-adder logic, written as simple Boolean equations.
// One bit of a ripple adder. The sum is the low bit of A + B + Cin; the carry feeds the next bit.
module adder_1(input A, B, Cin, output Sum, Cout);
    assign Sum = A ^ B ^ Cin;
    assign Cout = (A & B) | (A & Cin) | (B & Cin);
endmodule
