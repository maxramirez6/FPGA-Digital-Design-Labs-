`timescale 1ns/1ps
// Drive the board wrapper through its switches and buttons and observe product and status outputs.
module tb_board;
    reg clk=0,c=0,u=0;
    reg [15:0] sw=16'hf307;
    wire [15:0] led;
    wire green,red;
    integer accepted=0,pulses=0;
    // Shorten the debounce interval to test bounce and a second press during busy.
    multiplier_board_top #(2) dut(clk,c,u,sw,led,green,red);
    always #5 clk=~clk;
    always @(posedge clk) begin
        if(dut.core.load) accepted=accepted+1;
        if(dut.start) pulses=pulses+1;
    end
    task cycles(input integer n); repeat(n) @(negedge clk); endtask
    initial begin
        $dumpfile("board.vcd"); $dumpvars(0,dut);
        cycles(1); u=1; cycles(8); u=0; cycles(8);
        if({green,red,led}!==0) $fatal(1,"FAIL reset");
        c=1; cycles(1); c=0; cycles(8);
        if(pulses!=0) $fatal(1,"FAIL bounce");
        c=1; cycles(3); c=0; cycles(3); c=1; cycles(20);
        // >>> DEMO 14 | Two pulses but one accepted operation proves busy requests are discarded.
        if(pulses!=2 || accepted!=1 || {green,red,led}!=={2'b10,16'hffa5}) $fatal(1,"FAIL busy request");
        sw=16'h8080; cycles(20);
        if(led!==16'hffa5 || accepted!=1) $fatal(1,"FAIL held start");
        c=0; cycles(8); c=1; cycles(24);
        if(accepted!=2 || {green,red,led}!=={2'b10,16'h4000}) $fatal(1,"FAIL rearm");
        $display("PASS board: reset, bounce, busy press ignored, held press, switches, rearm; 0 failures");
        $finish;
    end
    initial #3000 $fatal(1,"FAIL board timeout");
endmodule
