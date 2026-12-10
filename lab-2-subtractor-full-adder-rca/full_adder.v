`timescale 1ns / 1ps

// 1-bit full adder derived from the truth table.
// Computes Sum and Cout without using '+'.
module full_adder (
    input  wire A,
    input  wire B,
    input  wire Cin,
    output wire Sum,
    output wire Cout
);
    assign Sum  = A ^ B ^ Cin;
    assign Cout = (A & B) | (A & Cin) | (B & Cin);
endmodule

