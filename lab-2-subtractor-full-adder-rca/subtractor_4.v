`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/08/2026 06:43:10 PM
// Design Name: 
// Module Name: subtractor_4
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


module subtractor_4
(
        // Four-bit operands; bit 0 is the least significant bit.
        input [3:0] i_A,
        input [3:0] i_B,
        // Borrow entering the least significant bit.
        input i_Bin,
        // Four difference bits and the borrow from the most significant stage.
        output [3:0] o_Diff,
        output o_Bout
);

// Each stage has a difference output and a borrow output.
// The borrow wires connect each stage to the next more significant bit.
wire w_sub1_diff;
wire w_sub1_bout;

wire w_sub2_diff;
wire w_sub2_bout;

wire w_sub3_diff;
wire w_sub3_bout;

wire w_sub4_diff;
wire w_sub4_bout;

// Stage 0 subtracts the least significant bits using the external input borrow.
subtractor sub_1
(
        .i_A(i_A[0]),
        .i_B(i_B[0]),
        .i_Bin(i_Bin),
        .o_Diff(w_sub1_diff),
        .o_Bout(w_sub1_bout)
);

// Stage 1 receives the borrow produced by stage 0.
subtractor sub_2
(
        .i_A(i_A[1]),
        .i_B(i_B[1]),
        .i_Bin(w_sub1_bout),
        .o_Diff(w_sub2_diff),
        .o_Bout(w_sub2_bout)
);

// Stage 2 receives the borrow produced by stage 1.
subtractor sub_3
(
        .i_A(i_A[2]),
        .i_B(i_B[2]),
        .i_Bin(w_sub2_bout),
        .o_Diff(w_sub3_diff),
        .o_Bout(w_sub3_bout)
);

// Stage 3 subtracts the most significant bits and produces the final borrow.
subtractor sub_4
(
        .i_A(i_A[3]),
        .i_B(i_B[3]),
        .i_Bin(w_sub3_bout),
        .o_Diff(w_sub4_diff),
        .o_Bout(w_sub4_bout)
);


// Reassemble the individual difference bits into the 4-bit output bus,
// keeping bit 3 at the left and bit 0 at the right.
assign o_Diff = {w_sub4_diff, w_sub3_diff, w_sub2_diff, w_sub1_diff};

// Note: o_Bout is declared above but is not currently driven by this design.
// To expose the final borrow, connect it to w_sub4_bout, e.g. assign o_Bout = w_sub4_bout;

endmodule
