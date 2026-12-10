// Schedule operand loading, eight magnitude updates and a final product write. The flags tell the caller when a result is valid.
module multiplier_controller(input clk, reset, start, last, output load, step, done, busy, output reg done_flag);
    localparam IDLE=2'd0, RUN=2'd1, DONE=2'd2;
    reg [1:0] state;
    // IDLE accepts Start at E0. RUN and DONE ignore additional requests.
    // >>> DEMO 02 | IDLE accepts start. RUN and DONE both keep busy high.
    assign busy = state != IDLE;
    assign load = !reset && state == IDLE && start;
    assign step = !reset && state == RUN;
    // DONE enables the product register for one edge; done_flag remembers completion afterward.
    assign done = !reset && state == DONE;
    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            done_flag <= 0;
        end else case (state)
            IDLE: if (load) begin
                state <= RUN;
                done_flag <= 0;
            end
            // E1 through E8 process bits 0 through 7. last selects the transition after E8.
            // >>> DEMO 03 | E8 enters DONE. E9 stores P and raises done_flag.
            RUN: if (last) state <= DONE;
            // At E9, done enables P and done_flag becomes sticky until reset or a new load.
            DONE: begin
                state <= IDLE;
                done_flag <= 1;
            end
            default: begin state <= IDLE; done_flag <= 0; end
        endcase
    end
endmodule
