// Bridge physical controls to the core: sample the switches, filter button levels and send one start event per press.
module multiplier_board_top #(parameter STABLE_CYCLES=1000000)(
    input CLK100MHZ,BTNC,BTNU, input [15:0] SW,
    output [15:0] LED, output LED16_G,LED16_R);
    (* ASYNC_REG="TRUE" *) reg [15:0] sw_meta=0, sw_sync=0;
    wire pressed, reset;
    reg previous=0;
    // Detect one rising edge so holding the button launches only once.
    // >>> DEMO 13 | A rising-edge detector turns a held button into one request.
    // A stable held button stays high, but the core sees start only on its rising edge.
    wire start = pressed && !previous;
    // Double-sample the switch bank before the core captures its operands.
    always @(posedge CLK100MHZ) begin
        sw_meta <= SW;
        sw_sync <= sw_meta;
        previous <= pressed;
    end
    // Center button starts the operation. Up supplies the synchronous reset.
    debouncer #(STABLE_CYCLES) start_filter(CLK100MHZ,1'b0,BTNC,pressed);
    debouncer #(STABLE_CYCLES) reset_filter(CLK100MHZ,1'b0,BTNU,reset);
    // Upper switches supply A, lower switches supply B. LEDs show the full product.
    signed_multiplier core(CLK100MHZ,reset,start,sw_sync[15:8],sw_sync[7:0],LED,LED16_R,LED16_G);
endmodule
