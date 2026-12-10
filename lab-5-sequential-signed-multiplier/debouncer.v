`timescale 1ns/1ps
// Adapted from the provided two-flop synchronizer/debouncer interface.
// Require a continuous stable interval instead of a wrapping 4-bit counter.
// Present a stable button level to downstream logic so contact bounce cannot repeatedly trigger the same action.
module debouncer #(parameter integer STABLE_CYCLES = 1000000)(
    input wire clk100Mhz, rst, i_sig,
    output reg o_sig_debounced
);
    localparam integer W = (STABLE_CYCLES <= 1) ? 1 : $clog2(STABLE_CYCLES);
    (* ASYNC_REG = "TRUE" *) reg meta, sync;
    reg [W-1:0] count;
    // Initialize both synchronizer stages and the stable-level counter at power-up.
    // >>> DEMO 11 | Lab 5 adds deterministic power-up values to the Lab 3 filter.
    initial begin meta=0; sync=0; count=0; o_sig_debounced=0; end
    always @(posedge clk100Mhz) begin
        if (rst) begin
            meta <= 0; sync <= 0; count <= 0; o_sig_debounced <= 0;
        end else begin
            // Synchronize the pin before qualifying a press or release.
            meta <= i_sig;
            sync <= meta;
            // Accept a new level only after STABLE_CYCLES consecutive differing samples.
            // >>> DEMO 12 | Qualify a new button level for one million clocks.
            if (sync == o_sig_debounced) count <= 0;
            else if (count == STABLE_CYCLES-1) begin
                o_sig_debounced <= sync;
                count <= 0;
            end else count <= count + 1'b1;
        end
    end
endmodule

