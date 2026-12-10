`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/08/2026 07:08:40 PM
// Design Name: 
// Module Name: adder_1
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


// One bit of a ripple adder. The sum is the low bit of A + B + Cin; the carry feeds the next bit.
module adder_1
(
        // One bit from each addend and the carry entering this bit position.
        input A,
        input B,
        input Cin,
        // This bit's sum and the carry passed to the next position.
        output Sum,
        output Cout
);

// Sum is 1 for the truth-table rows with an odd number of 1s (odd parity).
// This sum-of-products form implements that truth table without using '+' .
assign Sum = (!A && !B && Cin) || (!A && B && !Cin) || (A && !B & !Cin) || (A && B && Cin);

// Carry is 1 when at least two of A, B, and Cin are 1.
// These product terms are the rows of the full-adder truth table that generate carry.
assign Cout = (!A && B && Cin) || (A && !B && Cin) || (A && B && !Cin) || (A && B && Cin);

endmodule
