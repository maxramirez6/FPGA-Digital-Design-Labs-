`timescale 1ns/1ps
// Exercise carry selection across unequal stage widths and check the complete output.
module tb_vwcsa;
wire [5:0] done,failed;
adder_check #(4,2) n4(done[0],failed[0]);
adder_check #(9,2) n9(done[1],failed[1]);
adder_check #(15,2) n15(done[2],failed[2]);
adder_check #(30,2) n30(done[3],failed[3]);
adder_check #(60,2) n60(done[4],failed[4]);
adder_check #(130,2) n130(done[5],failed[5]);
initial begin wait(&done); if(|failed) $fatal(1,"VWCSA FAIL"); $display("VWCSA ALL WIDTHS PASS"); $finish; end
initial begin #100000; $fatal(1,"Timeout"); end
endmodule
