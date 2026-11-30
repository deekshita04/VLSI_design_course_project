`timescale 1ns / 1ps

module cla_4bit_registered_tb;

    reg        clk;
    reg  [3:0] A;
    reg  [3:0] B;
    reg        cin;

    wire [3:0] sum;
    wire       cout;

    reg [4:0] expected;

    integer i;
    integer j;
    integer k;
    integer errors;

    // Device Under Test
    cla_4bit_registered dut (
        .clk(clk),
        .A(A),
        .B(B),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    // 10 ns clock period = 100 MHz
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        $dumpfile("cla_4bit_registered.vcd");
        $dumpvars(0, cla_4bit_registered_tb);

        A      = 0;
        B      = 0;
        cin    = 0;
        errors = 0;

        // Ignore the first output because DFFs have no reset.
        repeat (2) @(posedge clk);

        // Exhaustive test
        for (k = 0; k < 2; k = k + 1) begin

            for (j = 0; j < 16; j = j + 1) begin

                for (i = 0; i < 16; i = i + 1) begin

                    // ------------------------------------
                    // Present A and B before a rising edge
                    // ------------------------------------
                    @(negedge clk);

                    A = i;
                    B = j;

                    // Keep cin unchanged until A/B are captured
                    @(posedge clk);

                    // Input DFFs have now captured A and B.
                    // Change cin just after the edge because cin
                    // is not registered in your physical design.
                    #1;
                    cin = k;

                    expected =
                        {1'b0, i[3:0]}
                      + {1'b0, j[3:0]}
                      + k;

                    // ------------------------------------
                    // Next rising edge:
                    // output DFFs capture CLA result
                    // ------------------------------------
                    @(posedge clk);

                    // Allow non-blocking DFF assignments to settle
                    #1;

                    if ({cout, sum} !== expected) begin

                        $display(
                            "ERROR: A=%d B=%d Cin=%b Expected=%d Actual=%d Time=%0t",
                            i,
                            j,
                            k,
                            expected,
                            {cout, sum},
                            $time
                        );

                        errors = errors + 1;

                    end

                end
            end
        end

        $display("");
        $display("======================================");

        if (errors == 0)
            $display("ALL 512 SEQUENTIAL TEST CASES PASSED");
        else
            $display("FAILED: %0d errors found", errors);

        $display("======================================");

        #20;
        $finish;

    end

endmodule