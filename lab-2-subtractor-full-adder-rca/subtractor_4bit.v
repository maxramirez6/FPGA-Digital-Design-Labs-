`timescale 1ns / 1ps

// A four-bit unsigned subtraction keeps the low four difference bits and exposes the final borrow separately.
module subtractor_4bit (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       Bin,
    output wire [3:0] Diff,
    output wire       Bout
);
    wire b1, b2, b3;

    full_subtractor fs0 (.A(A[0]), .B(B[0]), .Bin(Bin), .Diff(Diff[0]), .Bout(b1));
    full_subtractor fs1 (.A(A[1]), .B(B[1]), .Bin(b1),  .Diff(Diff[1]), .Bout(b2));
    full_subtractor fs2 (.A(A[2]), .B(B[2]), .Bin(b2),  .Diff(Diff[2]), .Bout(b3));
    full_subtractor fs3 (.A(A[3]), .B(B[3]), .Bin(b3),  .Diff(Diff[3]), .Bout(Bout));
endmodule

