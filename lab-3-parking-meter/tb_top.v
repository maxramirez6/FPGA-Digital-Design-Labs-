`timescale 1ns/1ps
// Exercise the connected meter through its external ports so the input, timing and display logic run together.
module tb_top;
 reg clk=0,rst=1,sw=0;
 reg [3:0] buttons=0;
 wire [7:0] an0,an1;
 wire [6:0] seg0,seg1;
 wire dp0,dp1,of0,of1;
 // Waveform stages: 0 reset, 1 idle, 2..5 four coins, 6 overflow,
 // 7 set15/countdown, 8 held coin, 9 countdown to expiry, 10 reset.
 reg [3:0] stage=0;
 always #5 clk=~clk;
 parking_meter_top #(.USE_CLA(0),.DEBOUNCE_CYCLES(4),.SECOND_CYCLES(200),
   .SCAN_CYCLES(3),.HALF_SECOND_CYCLES(100)) dut
   (clk,rst,sw,buttons,an0,seg0,dp0,of0);
 parking_meter_top #(.USE_CLA(1),.DEBOUNCE_CYCLES(4),.SECOND_CYCLES(200),
   .SCAN_CYCLES(3),.HALF_SECOND_CYCLES(100)) cla_dut
   (clk,rst,sw,buttons,an1,seg1,dp1,of1);
 always @(posedge clk) begin
   #2;
   if({an0,seg0,dp0,of0} !== {an1,seg1,dp1,of1}) $fatal(1,"Top variant mismatch");
   if(an0[7:3]!==5'b11111) $fatal(1,"Unused anodes enabled");
 end
 // Report pre-edge decisions and post-edge stored results separately.
 always @(posedge clk) begin
   if(!rst && dut.command != 0) begin
     $display("EVENT time_ns=%0t stage=%0d command=%0d credit=%0d old_seconds=%0d",
              $time,stage,dut.command,dut.credit,dut.seconds);
     #1;
     $display("RESULT seconds=%0d overflow=%b expired=%b",dut.seconds,of0,dut.expired);
   end
 end
 task cycles(input integer n);
   begin
   repeat(n) begin @(posedge clk); #1; end
   end
 endtask
 task press(input [3:0] b);
   begin
   @(negedge clk); buttons=b; cycles(12);
   @(negedge clk); buttons=0; cycles(12);
   end
 endtask
 initial begin
   $timeformat(-9,0,"",0);
   $dumpfile("tb_top.vcd"); $dumpvars(0,tb_top);
   cycles(3); @(negedge clk); rst=0; stage=1; cycles(12);
   if(dut.seconds!=0) $fatal(1,"Startup zero");
   stage=2; press(1); if(dut.seconds!=30) $fatal(1,"30 seconds");
   stage=3; press(2); if(dut.seconds!=150) $fatal(1,"120 seconds");
   stage=4; press(4); if(dut.seconds!=330) $fatal(1,"180 seconds");
   stage=5; press(8); if(dut.seconds!=630) $fatal(1,"300 seconds");
   stage=6; press(8); press(8);
   if(dut.seconds!=999 || !of0) $fatal(1,"Top overflow");
   stage=7; @(negedge clk); sw=1; cycles(250);
   if(dut.seconds!=14 || of0) $fatal(1,"Switch must load once then count down");
   @(negedge clk); sw=0; cycles(12);
   stage=8; @(negedge clk); buttons=1; cycles(250);
   if(dut.seconds!=43) $fatal(1,"Held coin/countdown: %0d",dut.seconds);
   stage=9; @(negedge clk); buttons=0; sw=1; cycles(12);
   if(dut.seconds!=15) $fatal(1,"Reload switch");
   cycles(3200);
   if(dut.seconds!=0 || !dut.expired) $fatal(1,"Integration expiry");
   stage=10; @(negedge clk); rst=1; cycles(2);
   if(dut.seconds!=0 || of0) $fatal(1,"Integration reset");
   $display("PASS tb_top: physical inputs, both adders, hold/rearm, saturation, expiry, pins");
   $finish;
 end
 initial begin #1000000; $fatal(1,"Watchdog timeout"); end
endmodule
