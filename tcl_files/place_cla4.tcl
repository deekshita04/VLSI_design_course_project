# =====================================================================
# FIXED 4-BIT CLA PLACEMENT SCRIPT FOR MAGIC
# =====================================================================
#
# IMPORTANT:
# Run in a writable parent cell, e.g.
#
#     load cla4_core
#     source place_cla4_fixed.tcl
#
# This version DOES NOT use "box position".
# Every child is placed directly in the parent coordinate system:
#
#     getcell <cell> child ll parent <x> <y>
#
# This avoids the "box is not in the same coordinate system" error.
#
# Placement only; routing is done afterward.
# =====================================================================


# ---------------------------------------------------------------------
# Coordinates
# ---------------------------------------------------------------------
set Y0 0
set Y1 450
set Y2 900
set Y3 1350

set XP_X     0
set GC_X     400
set GINV_X   570

set T1_X     720
set T2_X     970
set T3_X     1240
set T4_X     1530

set CARRY_X  1830
set SUM_X    2150


# ---------------------------------------------------------------------
# BIT 0
# ---------------------------------------------------------------------
# XP0 : P0 = A0 XOR B0
getcell xor2 child ll parent $XP_X $Y0

# N_GC0 : Gc0 = NAND(A0,B0)
getcell nand2 child ll parent $GC_X $Y0

# N_K0 : k0 = NAND(P0,cin)
getcell nand2 child ll parent $T1_X $Y0

# N_C1 : c1 = NAND(Gc0,k0)
getcell nand2 child ll parent $CARRY_X $Y0

# XS0 : S0 = P0 XOR cin
getcell xor2 child ll parent $SUM_X $Y0


# ---------------------------------------------------------------------
# BIT 1
# ---------------------------------------------------------------------
# XP1 : P1 = A1 XOR B1
getcell xor2 child ll parent $XP_X $Y1

# N_GC1 : Gc1 = NAND(A1,B1)
getcell nand2 child ll parent $GC_X $Y1

# I_G0 : G0 = INV(Gc0)
getcell inverter child ll parent $GINV_X $Y1

# N_K11 : k11 = NAND(P1,G0)
getcell nand2 child ll parent $T1_X $Y1

# N_K12 : k12 = NAND3(P1,P0,cin)
getcell nand3 child ll parent $T2_X $Y1

# N_C2 : c2 = NAND3(Gc1,k11,k12)
getcell nand3 child ll parent $CARRY_X $Y1

# XS1 : S1 = P1 XOR c1
getcell xor2 child ll parent $SUM_X $Y1


# ---------------------------------------------------------------------
# BIT 2
# ---------------------------------------------------------------------
# XP2 : P2 = A2 XOR B2
getcell xor2 child ll parent $XP_X $Y2

# N_GC2 : Gc2 = NAND(A2,B2)
getcell nand2 child ll parent $GC_X $Y2

# I_G1 : G1 = INV(Gc1)
getcell inverter child ll parent $GINV_X $Y2

# N_K21 : k21 = NAND(P2,G1)
getcell nand2 child ll parent $T1_X $Y2

# N_K22 : k22 = NAND3(P2,P1,G0)
getcell nand3 child ll parent $T2_X $Y2

# N_K23 : k23 = NAND4(P2,P1,P0,cin)
getcell nand4 child ll parent $T3_X $Y2

# N_C3 : c3 = NAND4(Gc2,k21,k22,k23)
getcell nand4 child ll parent $CARRY_X $Y2

# XS2 : S2 = P2 XOR c2
getcell xor2 child ll parent $SUM_X $Y2


# ---------------------------------------------------------------------
# BIT 3
# ---------------------------------------------------------------------
# XP3 : P3 = A3 XOR B3
getcell xor2 child ll parent $XP_X $Y3

# N_GC3 : Gc3 = NAND(A3,B3)
getcell nand2 child ll parent $GC_X $Y3

# I_G2 : G2 = INV(Gc2)
getcell inverter child ll parent $GINV_X $Y3

# N_K31 : k31 = NAND(P3,G2)
getcell nand2 child ll parent $T1_X $Y3

# N_K32 : k32 = NAND3(P3,P2,G1)
getcell nand3 child ll parent $T2_X $Y3

# N_K33 : k33 = NAND4(P3,P2,P1,G0)
getcell nand4 child ll parent $T3_X $Y3

# N_K34 : k34 = NAND5(P3,P2,P1,P0,cin)
getcell nand5 child ll parent $T4_X $Y3

# N_C4 : c4 = NAND5(Gc3,k31,k32,k33,k34)
getcell nand5 child ll parent $CARRY_X $Y3

# XS3 : S3 = P3 XOR c3
getcell xor2 child ll parent $SUM_X $Y3


# ---------------------------------------------------------------------
# Save placement
# ---------------------------------------------------------------------
save

puts "CLA4 placement complete."
puts "No instance renaming was attempted in this robust version."
puts "Placement map is documented in comments in place_cla4_fixed.tcl."
