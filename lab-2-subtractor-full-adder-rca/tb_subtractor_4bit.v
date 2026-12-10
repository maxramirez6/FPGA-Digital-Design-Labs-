`timescale 1ns / 1ps

// Exercise the four-bit subtractor and inspect the difference and borrow together so wraparound is visible.
module tb_subtractor_4bit;
    reg  [3:0] A, B;
    reg        Bin;
    wire [3:0] Diff;
    wire       Bout;
    integer    errors;
    reg  [4:0] expected;

    subtractor_4bit dut (.A(A), .B(B), .Bin(Bin), .Diff(Diff), .Bout(Bout));

    task check;
        input [3:0] test_a;
        input [3:0] test_b;
        input       test_bin;
        begin
            A = test_a; B = test_b; Bin = test_bin; #10;
            expected = {1'b0, test_a} - {1'b0, test_b} - test_bin;
            if ({Bout, Diff} !== expected) begin
                $display("FAIL A=%b B=%b Bin=%b -> Bout=%b Diff=%b expected=%b",
                         A, B, Bin, Bout, Diff, expected);
                errors = errors + 1;
            end else begin
                $display("PASS A=%b B=%b Bin=%b -> Bout=%b Diff=%b",
                         A, B, Bin, Bout, Diff);
            end
        end
    endtask

    initial begin
        $dumpfile("subtractor_4bit.vcd");
        $dumpvars(0, tb_subtractor_4bit);
        errors = 0;
        check(4'b1001, 4'b0011, 1'b1);
        check(4'b0011, 4'b0110, 1'b1);
        check(4'b1111, 4'b0001, 1'b0);
        // Extra cases show no-borrow, borrow, and zero behavior.
        check(4'b0000, 4'b0000, 1'b0);
        check(4'b0000, 4'b0000, 1'b1);
        if (errors == 0) $display("ALL SUBTRACTOR TESTS PASSED");
        else $display("SUBTRACTOR TESTS FAILED: %0d error(s)", errors);
        $finish;
    end
endmodule

