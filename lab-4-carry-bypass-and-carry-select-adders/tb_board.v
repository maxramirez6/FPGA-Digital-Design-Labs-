`timescale 1ns/1ps
// Drive the board wrapper with switch patterns and check how the sum and carry appear on the LEDs.
module tb_board;
reg [15:0] SW; wire [15:0] LED; reg [8:0] expected;
integer a,b; cba_board dut(SW,LED);
initial begin
for(a=0;a<256;a=a+1) for(b=0;b<256;b=b+1) begin
SW={a[7:0],b[7:0]};expected=a+b;#1;
if(LED!=={7'b0,expected}) $fatal(1,"BOARD FAIL A=%h B=%h",a,b);
end
$display("BOARD PASS: all 65536 operand pairs; unused LEDs zero");$finish;
end
endmodule
