`timescale 1ns/1ps
// Exercise carry bypass and local carry generation against the expected arithmetic result.
module tb_cba;
wire [6:0] done,failed;
adder_check #(4,0) n4(done[0],failed[0]);
adder_check #(8,0) n8(done[1],failed[1]);
adder_check #(16,0) n16(done[2],failed[2]);
adder_check #(32,0) n32(done[3],failed[3]);
adder_check #(64,0) n64(done[4],failed[4]);
adder_check #(128,0) n128(done[5],failed[5]);
adder_check #(60,0) n60(done[6],failed[6]);
initial begin wait(&done); if(|failed) $fatal(1,"CBA FAIL"); $display("CBA ALL WIDTHS PASS"); $finish; end
initial begin #100000; $fatal(1,"Timeout"); end
endmodule
