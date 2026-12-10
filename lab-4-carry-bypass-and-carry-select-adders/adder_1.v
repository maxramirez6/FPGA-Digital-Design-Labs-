`timescale 1ns / 1ps

// Lab 2 full-adder logic, written as simple Boolean equations.
module adder_1(input A, B, Cin, output Sum, Cout);
    assign Sum = A ^ B ^ Cin;
    assign Cout = (A & B) | (A & Cin) | (B & Cin);
endmodule
