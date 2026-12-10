`timescale 1ns/1ps
// Compare the core with signed reference products and check when the busy and completion signals change.
module tb_core;
    reg clk=0, reset=1, start=0;
    reg [7:0] A=0,B=0;
    wire [15:0] P;
    wire busy, done_flag;
    integer tests=0, i,j;
    signed_multiplier dut(clk,reset,start,A,B,P,busy,done_flag);
    always #5 clk=~clk;
    task tick; begin @(posedge clk); #1; end endtask
    task check(input condition, input [255:0] message);
        if (condition !== 1'b1) $fatal(1,"FAIL %s A=%0d B=%0d at %t",message,$signed(A),$signed(B),$time);
    endtask
    // Compare each iteration and the E9 result with a signed reference product.
    task product(input [7:0] a,b);
        reg signed [31:0] x,y,reference;
        reg [15:0] previous,acc,m;
        reg [7:0] q;
        integer k;
        begin
            // >>> DEMO 09 | Build the independent signed reference for comparison.
            x={{24{a[7]}},a}; y={{24{b[7]}},b}; reference=x*y;
            previous=P; acc=0; m=x<0 ? -x:x; q=y<0 ? -y:y;
            @(negedge clk); A=a; B=b; start=1; tick;
            check(busy && !done_flag && P==previous,"accept");
            for(k=0;k<8;k=k+1) begin
                @(negedge clk); A=~a; B=~b; start=(k==3);
                check(dut.step && dut.dp.count==k && dut.dp.Q==q && dut.dp.M==m,"step controls");
                if(q[0]) acc=acc+m;
                m=m<<1; q=q>>1;
                tick;
                check(busy && !done_flag && P==previous && dut.dp.ACC==acc,"iteration");
            end
            @(negedge clk); start=1; check(dut.done,"DONE enable"); tick;
            check(!busy && done_flag,"E9 completion");
            check(P==reference[15:0],"arithmetic");
            start=0; tests=tests+1;
            if(tests<=11) $display("PASS %0d x %0d = %0d (%h)",x,y,$signed(P),P);
        end
    endtask
    initial begin
        $dumpfile("core.vcd"); $dumpvars(0,dut);
        tick; reset=0;
        product(0,0); product(0,-128); product(1,-128); product(-1,-128);
        product(13,7); product(-13,7); product(13,-7); product(-13,-7);
        product(127,127); product(-128,127); product(-128,-128);
        repeat(3) begin tick; check(done_flag && !busy && P==16'h4000,"sticky done"); end
        @(negedge clk); start=1; tick; start=0; repeat(3) tick;
        @(negedge clk); reset=1; start=1; tick;
        check(!busy && !done_flag && P==0,"reset priority");
        reset=0; start=0;
        repeat(10) begin tick; check(!busy && !done_flag && P==0,"abort"); end
        product(13,7);
        @(negedge clk); reset=1; tick;
        check(!busy && !done_flag && P==0,"reset after completion");
        reset=0;
        $dumpoff;
        repeat(256) product($random,$random);
        for(i=0;i<256;i=i+1) for(j=0;j<256;j=j+1) product(i,j);
        // >>> DEMO 10 | Show the final count after all self-checks finish.
        $display("PASS %0d operations; arithmetic, protocol and timeout failures: 0",tests);
        $finish;
    end
    initial #7000000 $fatal(1,"FAIL core timeout");
endmodule

