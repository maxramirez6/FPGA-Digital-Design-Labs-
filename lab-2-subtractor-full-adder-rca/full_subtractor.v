`timescale 1ns / 1ps

// 1-bit full subtractor derived from the truth table.
// Computes Diff and Bout for A - B - Bin without using '-'.
module full_subtractor (
    input  wire A,
    input  wire B,
    input  wire Bin,
    output wire Diff,
    output wire Bout
);
    assign Diff = A ^ B ^ Bin;
    assign Bout = ((~A) & B) | ((~A) & Bin) | (B & Bin);
endmodule

