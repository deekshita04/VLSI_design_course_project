module cla_4bit_registered (
    input  wire       clk,
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);

    wire [3:0] A_reg;
    wire [3:0] B_reg;

    wire [3:0] sum_comb;
    wire       cout_comb;

    // Input DFFs
    dff dffa0 (.clk(clk), .d(A[0]), .q(A_reg[0]));
    dff dffa1 (.clk(clk), .d(A[1]), .q(A_reg[1]));
    dff dffa2 (.clk(clk), .d(A[2]), .q(A_reg[2]));
    dff dffa3 (.clk(clk), .d(A[3]), .q(A_reg[3]));

    dff dffb0 (.clk(clk), .d(B[0]), .q(B_reg[0]));
    dff dffb1 (.clk(clk), .d(B[1]), .q(B_reg[1]));
    dff dffb2 (.clk(clk), .d(B[2]), .q(B_reg[2]));
    dff dffb3 (.clk(clk), .d(B[3]), .q(B_reg[3]));

    // Your existing combinational CLA
    cla_4bit CLA (
        .A(A_reg),
        .B(B_reg),
        .cin(cin),
        .sum(sum_comb),
        .cout(cout_comb)
    );

    // Output DFFs
    dff dffs0 (.clk(clk), .d(sum_comb[0]), .q(sum[0]));
    dff dffs1 (.clk(clk), .d(sum_comb[1]), .q(sum[1]));
    dff dffs2 (.clk(clk), .d(sum_comb[2]), .q(sum[2]));
    dff dffs3 (.clk(clk), .d(sum_comb[3]), .q(sum[3]));

    dff dffcout (.clk(clk), .d(cout_comb), .q(cout));

endmodule