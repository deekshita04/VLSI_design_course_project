module cla(
    input wire A, 
    input wire B, 
    input wire cin, 
    output wire S,
    output wire cout);

    wire P, G;

    wire p_cin;

    xor g1(P, A, B);
    and g2(G, A, B);
    xor g3(S, P, cin);
    and g4(p_cin, P, cin);
    or  g5(cout, G, p_cin);

endmodule



`timescale 1ns / 1ps

module cla_4bit (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);

    // Pi = Ai XOR Bi

    wire P0, P1, P2, P3;

    xor xor2_0 (P0, A[0], B[0]);
    xor xor2_2 (P1, A[1], B[1]);
    xor xor2_4 (P2, A[2], B[2]);
    xor xor2_6 (P3, A[3], B[3]);


    wire G_c0, G_c1, G_c2, G_c3;
    wire G0, G1, G2;

    nand nand2_0 (G_c0, A[0], B[0]);
    nand nand2_3 (G_c1, A[1], B[1]);
    nand nand2_5 (G_c2, A[2], B[2]);
    nand nand2_7 (G_c3, A[3], B[3]);

    not inverter_0 (G0, G_c0);
    not inverter_1 (G1, G_c1);
    not inverter_2 (G2, G_c2);

    //Carry C1
    // K0 = ~(P0.Cin)
    // C1 = ~(G_c0.K0)
    wire K0;
    wire C1;
    nand nand2_1 (K0, P0, cin);
    nand nand2_2 (C1, K0, G_c0);

    //Carry C2
    // k11 = ~(P1.G0)
    // k12 = ~(P1.P0.Cin)
    // C2 = ~(G_c1.k11.k12)
    wire k11, k12;
    wire C2;
    nand nand2_4 (k11, P1, G0);
    nand nand3_0 (k12,P1,P0,cin);
    nand nand3_1 (C2,G_c1,k11,k12);

    //Carry C3
    // k21 = ~(P2.G1)
    // k22 = ~(P2.P1.G0)
    // k23 = ~(P2.P1.P0.Cin)
    // C3 = ~(G_c2.k21.k22.k23)
    wire k21, k22, k23;
    wire C3;
    nand nand2_6 ( k21, P2,  G1);
    nand nand3_2 (k22,P2,P1,G0);
    nand nand4_0 (k23,P2,P1,P0,cin);
    nand nand4_1 (C3,G_c2,k21,k22,k23);


    // Carry C4
    // k31 = ~(P3.G2)
    // k32 = ~(P3.P2.G1)
    // k33 = ~(P3.P2.P1.G0)
    // k34 = ~(P3.P2.P1.P0.Cin)
    // C4 = ~(G_c3.k31.k32.k33.k34)
    wire k31, k32, k33, k34;
    wire C4;
    nand nand2_8 (k31,P3,G2);
    nand nand3_3 (k32,P3,P2,G1);
    nand nand4_2 (k33,P3,P2,P1,G0);
    nand nand5_0 (k34,P3,P2,P1,P0,cin);
    nand nand5_1 (C4,G_c3,k31,k32,k33,k34);

    // Si = Pi XOR Ci
    xor xor2_1 (sum[0], P0, cin);
    xor xor2_3 (sum[1], P1, C1);
    xor xor2_5 (sum[2], P2, C2);
    xor xor2_7 (sum[3], P3, C3);


    // Final carry
    assign cout = C4;

endmodule
