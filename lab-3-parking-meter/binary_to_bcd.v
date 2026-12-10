`timescale 1ns/1ps
// Unrolled double dabble. No division or remainder operators.
// Combinational module: rst clears its output; it has no storage to reset.
// Convert the binary time to decimal digits before scanning the display. Each nibble represents one position.
module binary_to_bcd(input wire rst, input wire [9:0] binary,
                     output reg [11:0] bcd);
    integer i;
    reg [11:0] work;
    always @(*) begin
        work = 0;
        for(i=9;i>=0;i=i-1) begin
            if(work[3:0] >= 5) work[3:0] = work[3:0] + 4'd3;
            if(work[7:4] >= 5) work[7:4] = work[7:4] + 4'd3;
            if(work[11:8] >= 5) work[11:8] = work[11:8] + 4'd3;
            work = {work[10:0],binary[i]};
        end
        bcd = rst ? 12'b0 : work;
    end
endmodule
