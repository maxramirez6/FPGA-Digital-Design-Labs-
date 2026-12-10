//Active low 1-digit 7 seg displayer
// Translate a decimal digit into the segment pattern needed to draw it on the board.
module bcd_seven_1digit(bcd, seven);
    input [3:0] bcd;
    output reg [7:1] seven;
   
    always @(bcd)
    begin
        case(bcd)
            0: seven = 7'b1000000;
            1: seven = 7'b1111001;
            2: seven = 7'b0100100;
            3: seven = 7'b0110000;
            4: seven = 7'b0011001;
            5: seven = 7'b0010010;
            6: seven = 7'b0000010;
            7: seven = 7'b1111000;
            8: seven = 7'b0000000;
            9: seven = 7'b0011000;
            10: seven = 7'b1110111; //For '_'
            default: seven = 7'b1111111;
        endcase
   
    end
endmodule

// Drive several digits through shared segment lines by enabling one position at a time.
module bcd_seven_4digit(clk100Mhz, rst, display, anode, cathode, DP,flash_flag);
    input clk100Mhz, rst;
    input [12:0] display;
    input flash_flag;
   
    output reg DP;
    output reg [3:0] anode;
    output [7:1] cathode;
   
//    wire distance_flag;
    reg [16:0] counter;
    reg [1:0] counter_1kHz;
    reg [3:0] digit;
   
    bcd_seven_1digit digit_1(digit, cathode);
   
    //Generate a 1 kHz counter
    always @(posedge clk100Mhz)
    begin
        if(rst)
        begin
            counter <= 0;
            counter_1kHz <= 0;
        end
        else
        begin
            if(counter <= 17'd100000)
            begin
                counter <= counter + 1;
            end
            else
            begin
                if (counter_1kHz <= 2'd3) begin
                    counter <= 0;
                    counter_1kHz <= counter_1kHz + 1;
                 end
                 else begin
                 counter <= 0;
                    counter_1kHz <= 0;
                 
                 end
            end
        end
    end
   
    //Use the 1 kHz counter to refresh the 7 segments
    always @(*)
    begin
    
        if (flash_flag==0) begin
            case(counter_1kHz)
                0: {anode, digit, DP} = {4'b1110, display[3:0], 1'd1};
                1: {anode, digit, DP} = {4'b1101, display[7:4], 1'd1};
                2: {anode, digit, DP} = {4'b1011, display[11:8], 1'd1};
                3: {anode, digit, DP} = {4'b0111, {3'b000,display[12]}, 1'd1};
            endcase
          end
          else anode=4'b1111;
    end

endmodule
