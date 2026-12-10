`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/08/2026 06:36:11 PM
// Design Name: 
// Module Name: subtractor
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


// This cell computes a difference bit and a borrow request for the column immediately to its left.
module subtractor
(
        // One bit from each operand and the borrow entering this bit position.
        input i_A,
        input i_B,
        input i_Bin,
        // This bit's difference and the borrow passed to the next position.
        output o_Diff,
        output o_Bout
);

// Difference is 1 for the truth-table rows with an odd number of 1s.
// The SOP expression implements A - B - Bin without using the '-' operator.
assign o_Diff = (!i_A && !i_B & i_Bin) || (!i_A && i_B && !i_Bin) || (i_A && !i_B && !i_Bin) || (i_A && i_B && i_Bin);

// Borrow is needed when the current A bit cannot cover B plus the incoming borrow.
// These product terms are exactly the borrow=1 rows in the full-subtractor table.
assign o_Bout = (!i_A && !i_B & i_Bin) || (!i_A && i_B && !i_Bin) || (!i_A && i_B && i_Bin) || (i_A && i_B && i_Bin);

endmodule
