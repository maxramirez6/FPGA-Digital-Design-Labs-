// Multiply magnitudes one multiplier bit per cycle; remember the sign and apply it when writing the product.
module multiplier_datapath(input clk, reset, load, step, done, input [7:0] A,B, output last, output reg [15:0] P);
    // >>> DEMO 04 | Show the widths of M, ACC, Q, count and neg.
    reg [15:0] M, ACC;
    reg [7:0] Q;
    reg [2:0] count;
    reg neg;
    // Sign-extend before negating so -128 becomes unsigned magnitude 128.
    function [8:0] magnitude(input [7:0] operand);
        reg [8:0] extended;
        begin
            // >>> DEMO 05 | Copy the sign bit before negation so magnitude 128 fits.
            // The extra sign bit lets the magnitude conversion represent +128 when the input is -128.
            extended = {operand[7],operand};
            magnitude = operand[7] ? -extended : extended;
        end
    endfunction
    assign last = count == 3'd7;
    always @(posedge clk) begin
        if (reset) begin
            M <= 0; Q <= 0; ACC <= 0; count <= 0; neg <= 0; P <= 0;
        // Capture the operands and their sign once. P holds the previous completed result.
        end else if (load) begin
            // >>> DEMO 06 | E0 captures magnitudes and sign; the old P holds.
            M <= {7'b0,magnitude(A)};
            Q <= magnitude(B);
            ACC <= 0; count <= 0; neg <= A[7] ^ B[7];
        end else if (step) begin
            // The low multiplier bit selects whether to add the current shifted M.
            // >>> DEMO 07 | E1-E8 reuse the adder, then shift M and Q.
            // Bit zero selects this partial product. Nonblocking updates use the pre-edge values of M and Q.
            if (Q[0]) ACC <= ACC + M;
            // Shift both registers after using their pre-edge values for this iteration.
            M <= M << 1;
            Q <= Q >> 1;
            if (!last) count <= count + 1'b1;
        // After iteration eight, ACC includes the final addition. Restore the sign at E9.
        // >>> DEMO 08 | E9 stores the signed value of the completed accumulator.
        end else if (done) P <= neg ? -ACC : ACC;
    end
endmodule
