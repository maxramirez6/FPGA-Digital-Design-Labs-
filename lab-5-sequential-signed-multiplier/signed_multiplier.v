// The core connects the control signals to the arithmetic registers.
// Connect control enables to the datapath and feed its last-iteration indication back to the controller.
module signed_multiplier(input clk, reset, start, input [7:0] A,B, output [15:0] P, output busy, done_flag);
    wire load, step, done, last;
    // The controller issues load, step and done. The datapath returns last.
    // >>> DEMO 01 | Follow load, step, done and last between controller and datapath.
    multiplier_controller ctrl(clk,reset,start,last,load,step,done,busy,done_flag);
    multiplier_datapath dp(clk,reset,load,step,done,A,B,last,P);
endmodule
