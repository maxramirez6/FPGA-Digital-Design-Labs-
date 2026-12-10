`timescale 1ns / 1ps

// Drive the RCA, allow its wires to settle, then check the sum and final carry together against a five-bit result.
module tb_rca_4bit;
    reg  [3:0] A, B;
    reg        Cin;
    wire [3:0] Sum;
    wire       Cout;
    integer    errors;
    reg  [4:0] expected;

    rca_4bit dut (.A(A), .B(B), .Cin(Cin), .Sum(Sum), .Cout(Cout));

    task check;
        input [3:0] test_a;
        input [3:0] test_b;
        input       test_cin;
        begin
            A = test_a; B = test_b; Cin = test_cin; #10;
            expected = {1'b0, test_a} + {1'b0, test_b} + test_cin;
            if ({Cout, Sum} !== expected) begin
                $display("FAIL A=%b B=%b Cin=%b -> Cout=%b Sum=%b expected=%b",
                         A, B, Cin, Cout, Sum, expected);
                errors = errors + 1;
            end else begin
                $display("PASS A=%b B=%b Cin=%b -> Cout=%b Sum=%b carries=%b%b%b",
                         A, B, Cin, Cout, Sum, dut.c3, dut.c2, dut.c1);
            end
        end
    endtask

    initial begin
        $dumpfile("rca_4bit.vcd");
        $dumpvars(0, tb_rca_4bit);
        errors = 0;
        check(4'b0000, 4'b0000, 1'b0);
        check(4'b0011, 4'b0101, 1'b0);
        check(4'b1111, 4'b0001, 1'b0);
        check(4'b1010, 4'b0101, 1'b1);
        check(4'b1111, 4'b1111, 1'b1);
        if (errors == 0) $display("ALL RCA TESTS PASSED");
        else $display("RCA TESTS FAILED: %0d error(s)", errors);
        $finish;
    end
endmodule

