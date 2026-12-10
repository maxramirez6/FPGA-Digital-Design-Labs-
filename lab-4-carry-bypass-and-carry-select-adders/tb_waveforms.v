`timescale 1ns/1ps
// Start representative widths and architectures together to capture comparable carry behavior in one simulation.
module tb_waveforms;
initial begin $dumpfile("representative.vcd"); $dumpvars(0,tb_waveforms); end
wave_case #(16,0) cba_16();
wave_case #(32,0) cba_32();
wave_case #(128,0) cba_128();
wave_case #(16,1) csa_16();
wave_case #(32,1) csa_32();
wave_case #(128,1) csa_128();
wave_case #(15,2) vwcsa_15();
wave_case #(60,2) vwcsa_60();
wave_case #(130,2) vwcsa_130();
initial begin #161; $display("REPRESENTATIVE WAVEFORMS PASS"); $finish; end
endmodule
// Apply one sequence of operand pairs to the selected architecture and compare the complete result before the next vector.
module wave_case #(parameter N=16,TYPE=0)();
reg [N-1:0] A=0,B=0; reg Cin=0;
wire [N-1:0] Sum; wire Cout; reg [N:0] expected;
generate if(TYPE==0) cba #(N) dut(A,B,Cin,Sum,Cout);
else if(TYPE==1) csa #(N) dut(A,B,Cin,Sum,Cout);
else vwcsa #(N) dut(A,B,Cin,Sum,Cout); endgenerate
task apply; input [N-1:0] a,b; input c;
begin A=a;B=b;Cin=c;expected={1'b0,a}+{1'b0,b}+c; #1;
if({Cout,Sum}!==expected) $fatal(1,"Waveform FAIL N=%0d TYPE=%0d",N,TYPE);
#19; end endtask
initial begin
apply(0,0,0);apply(0,0,1);apply(15,1,0);apply(255,1,0);
apply({N{1'b1}},0,1);apply({N{1'b1}},1,0);
apply({N{1'b1}},{N{1'b1}},1);apply(3,5,0);
end
endmodule

