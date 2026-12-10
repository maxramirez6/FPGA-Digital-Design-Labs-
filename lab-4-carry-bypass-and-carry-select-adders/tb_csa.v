`timescale 1ns/1ps
// Exercise the fixed-width carry-select design with operand patterns that change the carry decision.
module tb_csa;
wire [6:0] done,failed;
adder_check #(4,1) n4(done[0],failed[0]);
adder_check #(8,1) n8(done[1],failed[1]);
adder_check #(16,1) n16(done[2],failed[2]);
adder_check #(32,1) n32(done[3],failed[3]);
adder_check #(64,1) n64(done[4],failed[4]);
adder_check #(128,1) n128(done[5],failed[5]);
adder_check #(60,1) n60(done[6],failed[6]);
initial begin wait(&done); if(|failed) $fatal(1,"CSA FAIL"); $display("CSA ALL WIDTHS PASS"); $finish; end
initial begin #100000; $fatal(1,"Timeout"); end
endmodule
