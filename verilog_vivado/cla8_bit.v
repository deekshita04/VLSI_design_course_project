`timescale 1ns / 1ps

module cla_simd_8bit (
    input  wire [7:0] A,
    input  wire [7:0] B,
    input  wire       SIMD,

    output wire [7:0] S,
    output wire       cout
);

    // Carry between the two 4-bit CLAs
    wire cout1;

    // Carry input to CLA1 is fixed to zero
    wire cin1;
    assign cin1 = 1'b0;

    // Carry input to CLA2
    wire cin2;

    // -------------------------------------------------
    // Lower 4-bit CLA
    // A[3:0] + B[3:0]
    // -------------------------------------------------

    cla_4bit CLA1 (
        .A    (A[3:0]),
        .B    (B[3:0]),
        .cin  (cin1),
        .sum  (S[3:0]),
        .cout (cout1)
    );


    // -------------------------------------------------
    // SIMD carry control
    //
    // SIMD = 0 : cin2 = 0
    //            two independent 4-bit additions
    //
    // SIMD = 1 : cin2 = cout1
    //            one complete 8-bit addition
    // -------------------------------------------------

    and carry_gate (
        cin2,
        cout1,
        SIMD
    );


    // -------------------------------------------------
    // Upper 4-bit CLA
    // A[7:4] + B[7:4]
    // -------------------------------------------------

    cla_4bit CLA2 (
        .A    (A[7:4]),
        .B    (B[7:4]),
        .cin  (cin2),
        .sum  (S[7:4]),
        .cout (cout)
    );

endmodule