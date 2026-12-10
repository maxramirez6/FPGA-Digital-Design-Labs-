`timescale 1ns / 1ps

// Simulation source only. Select tb_lab4 to check every required width.
// Run the adder checks from a common simulation top so a failure can be traced to the relevant architecture.
module tb_lab4;
    initial begin #100000; $fatal(1,"Watchdog timeout"); end
    wire [21:0] done, failed;
    genvar arch, size;
    generate
        for (arch = 0; arch < 3; arch = arch + 1) begin : architectures
            for (size = 0; size < 7; size = size + 1) begin : widths
                localparam N = (size == 6) ? 60 :
                    (arch != 2) ? (4 << size) :
                    (size == 0) ? 4 : (size == 1) ? 9 :
                    (size == 2) ? 15 : (size == 3) ? 30 :
                    (size == 4) ? 60 : 130;
                adder_check #(N, arch) check_adder(
                    done[arch*7+size], failed[arch*7+size]);
            end
        end
    endgenerate
    registered_check check_registers(done[21], failed[21]);

    initial begin
        wait (&done);
        if (|failed) $fatal(1,"LAB 4: FAIL");
        else $display("LAB 4: PASS");
        $finish;
    end
endmodule

// TYPE: 0 = CBA, 1 = CSA, 2 = VWCSA.
// Apply the same arithmetic reference to the selected design and width; include the carry bit in the comparison.
module adder_check #(parameter N = 60, TYPE = 0)(
    output reg done, failed
);
    reg [N-1:0] A, B;
    reg Cin;
    wire [N-1:0] Sum;
    wire Cout;
    reg [N:0] expected;
    reg [N-1:0] pattern;
    integer i, j, errors, tests;

    generate
        if (TYPE == 0) begin : bypass
            cba #(N) dut(A, B, Cin, Sum, Cout);
        end else if (TYPE == 1) begin : select_fixed
            csa #(N) dut(A, B, Cin, Sum, Cout);
        end else begin : select_variable
            vwcsa #(N) dut(A, B, Cin, Sum, Cout);
        end
    endgenerate

    task check;
        input [N-1:0] a_value, b_value;
        input carry_value;
        begin
            A = a_value;
            B = b_value;
            Cin = carry_value;
            expected = {1'b0, A} + {1'b0, B} + {{N{1'b0}}, Cin};
            tests = tests + 1;
            #10;
            if ({Cout, Sum} !== expected) begin
                errors = errors + 1;
                $display("FAIL type=%0d N=%0d A=%h B=%h Cin=%b got=%h expected=%h",
                         TYPE, N, A, B, Cin, {Cout, Sum}, expected);
            end
        end
    endtask

    initial begin
        done = 0;
        failed = 0;
        errors = 0; tests = 0;
        check(0, 0, 0);
        check(0, 0, 1);
        check(1, 1, 0);
        check({N{1'b1}}, 0, 0);
        check({N{1'b1}}, 0, 1);
        check({N{1'b1}}, 1, 0);
        check({N{1'b1}}, {N{1'b1}}, 0);
        check({N{1'b1}}, {N{1'b1}}, 1);

        // Carry chains ending at every bit include every stage boundary.
        pattern = 0;
        for (i = 0; i < N; i = i + 1) begin
            pattern[i] = 1'b1;
            check(pattern, 1, 0);
            check(pattern, 0, 1);
        end
        for (i = 0; i < 100; i = i + 1) begin
            // Fill all bits, including operands wider than $random's 32 bits.
            for (j = 0; j < N; j = j + 1) begin
                A[j] = $random;
                B[j] = $random;
            end
            check(A, B, i % 2);
        end
        failed = (errors != 0);
        if (failed) $display("type=%0d N=%0d: FAIL (%0d errors)", TYPE, N, errors);
        else $display("type=%0d N=%0d: PASS tests=%0d", TYPE, N, tests);
        done = 1;
    end
endmodule

// Check all three wrappers against the previous rising edge's input sample.
// Check the registered wrappers at clock boundaries so the expected result is aligned with the sampled inputs.
module registered_check(output reg done, failed);
    reg clk = 0;
    reg [59:0] A, B;
    reg Cin;
    wire [59:0] sum_cba, sum_csa, sum_vwcsa;
    wire cout_cba, cout_csa, cout_vwcsa;
    reg [60:0] expected;
    integer i, j, errors, tests;

    cba_registered dut_cba(clk, A, B, Cin, sum_cba, cout_cba);
    csa_registered dut_csa(clk, A, B, Cin, sum_csa, cout_csa);
    vwcsa_registered dut_vwcsa(clk, A, B, Cin, sum_vwcsa, cout_vwcsa);
    always #5 clk = ~clk;

    initial begin
        done = 0;
        failed = 0;
        errors = 0; tests = 0;
        A = 0;
        B = 0;
        Cin = 0;
        expected = 0;
        // First edge fills the input registers; the initial output is unknown.
        @(posedge clk);
        for (i = 0; i < 105; i = i + 1) begin
            @(negedge clk);
            for (j = 0; j < 60; j = j + 1) begin
                A[j] = $random;
                B[j] = $random;
            end
            Cin = i % 2;
            if (i == 0 || i >= 103) begin A = 0; B = 0; Cin = 0; end
            if (i == 1) begin A = {60{1'b1}}; B = 0; Cin = 1; end
            if (i == 2) begin A = {60{1'b1}}; B = {60{1'b1}}; Cin = 1; end
            @(posedge clk);
            #1; // Allow nonblocking register assignments to finish.
            if ({cout_cba, sum_cba} !== expected ||
                {cout_csa, sum_csa} !== expected ||
                {cout_vwcsa, sum_vwcsa} !== expected) begin
                errors = errors + 1;
                $display("Registered FAIL sample=%0d expected=%h CBA=%h CSA=%h VWCSA=%h",
                    i, expected, {cout_cba, sum_cba},
                    {cout_csa, sum_csa}, {cout_vwcsa, sum_vwcsa});
            end
            expected = {1'b0, A} + {1'b0, B} + {60'b0, Cin};
        end
        failed = (errors != 0);
        if (failed) $display("Registered wrappers: FAIL (%0d errors)", errors);
        else $display("Registered wrappers: PASS");
        done = 1;
    end
endmodule
