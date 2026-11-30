# ================================================================
# SAFE LABELING SCRIPT FOR CURRENT cla4_core.mag
# ================================================================
#
# IMPORTANT:
# This script DOES NOT repair wiring.
# It labels only source-side nodes that are currently unlabeled.
#
# For nodes that are presently physically split (C2, k22, etc.),
# this script uses *_SRC diagnostic names so Magic extraction
# cannot silently merge disconnected wires by identical labels.
#
# Run with cla4_core as the writable edit cell:
#     load cla4_core
#     source label_cla4_unlabeled_safe.tcl
#
# After all physical routes are fixed, change *_SRC to the final
# signal name and remove/move any incorrect duplicate labels.
# ================================================================


# ---------- Bit 2 / carry-stage nodes ----------

# G1 = inverter_1 output
box values 628 950 632 954
label G1 center metal1

# C2 source = nand3_1 output.
# There is already a disconnected top-level "C2" label elsewhere,
# so use C2_SRC until the physical C2 route is completed.
box values 1981 507 1986 513
label C2_SRC center metal1

# k22 source = nand3_2 output.
# A disconnected sink-side "k22" label already exists near the C3 combiner.
box values 1122 964 1128 968
label k22_SRC center metal1

# C3 = nand4_1 output
box values 2040 975 2048 978
label C3 center metal1


# ---------- Bit 3 propagate/generate/product nodes ----------

# P3 = xor2_6 output route
box values 231 1495 236 1505
label P3 center metal2

# G_c3 = nand2_7 output
box values 505 1406 515 1410
label G_c3 center metal1

# G2 = inverter_2 output
box values 640 1400 650 1404
label G2 center metal1

# k31 = nand2_8 output
box values 825 1406 835 1410
label k31 center metal1

# k32 = nand3_3 output
box values 1130 1414 1140 1418
label k32 center metal1

# k33 = nand4_2 output
box values 1450 1425 1460 1429
label k33 center metal1

# k34 = nand5_0 output route.
# Coordinate inferred from the parent route immediately leaving nand5_0.
box values 1792 1433 1800 1437
label k34 center metal1

# C4 = nand5_1 output route.
# Coordinate inferred from the parent route immediately leaving nand5_1.
box values 2088 1434 2098 1438
label C4 center metal1


# ---------- S3 ----------
#
# S3 is NOT labeled here because the current parent cell has no
# top-level metal connected to xor2_7.y.  First route the xor2_7
# output into the parent, then label that parent metal "S3".
#
# xor2_7.y is approximately at parent coordinate (2378,1474)
# and is on metal2 in the xor2 cell.


save

puts "Safe CLA labels added."
puts "C2_SRC and k22_SRC are diagnostic names because those nets are physically split."
puts "S3 was not labeled because its output is not yet routed into the parent."
puts "Do not rename *_SRC to final names until physical continuity is fixed."
