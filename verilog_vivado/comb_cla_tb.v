`timescale 1ns / 1ps

module cla_4bit_tb;

    reg  [3:0] A;
    reg  [3:0] B;
    reg        cin;

    wire [3:0] sum;
    wire       cout;

    reg  [4:0] expected;

    integer i;
    integer j;
    integer k;
    integer errors;

    // Device Under Test
    cla_4bit dut (
        .A(A),
        .B(B),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin

        // Waveform dump
        $dumpfile("cla_4bit.vcd");
        $dumpvars(0, cla_4bit_tb);

        errors = 0;

        A   = 4'b0000;
        B   = 4'b0000;
        cin = 1'b0;

        #10;

        // Exhaustive verification:
        // 16 A values × 16 B values × 2 Cin values = 512 cases
        for (k = 0; k < 2; k = k + 1) begin

            cin = k;

            for (j = 0; j < 16; j = j + 1) begin

                B = j;

                for (i = 0; i < 16; i = i + 1) begin

                    A = i;

                    // Allow combinational logic to settle
                    #10;

                    expected =
                        {1'b0, A}
                      + {1'b0, B}
                      + cin;

                    if ({cout, sum} !== expected) begin

                        $display(
                            "ERROR: A=%d B=%d Cin=%b Expected=%d Actual=%d",
                            A,
                            B,
                            cin,
                            expected,
                            {cout, sum}
                        );

                        errors = errors + 1;

                    end
                    else begin

                        $display(
                            "PASS : A=%d B=%d Cin=%b Sum=%d",
                            A,
                            B,
                            cin,
                            {cout, sum}
                        );

                    end

                end
            end
        end

        $display("----------------------------------------");

        if (errors == 0)
            $display("ALL 512 TEST CASES PASSED");
        else
            $display("TEST FAILED: %d errors found", errors);

        $display("----------------------------------------");

        #10;
        $finish;

    end

endmodule